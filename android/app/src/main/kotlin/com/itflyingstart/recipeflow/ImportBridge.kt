package com.itflyingstart.recipeflow

import android.content.Context
import android.net.Uri
import android.os.Build
import com.google.mlkit.genai.common.DownloadStatus
import com.google.mlkit.genai.common.FeatureStatus
import com.google.mlkit.genai.prompt.Generation
import com.google.mlkit.genai.prompt.GenerativeModel
import com.google.mlkit.genai.prompt.TextPart
import com.google.mlkit.genai.prompt.generateContentRequest
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/**
 * What importing a recipe needs from Android. Everything runs on the device,
 * and nothing about the content is logged.
 */
class ImportBridge(
    private val context: Context,
    messenger: BinaryMessenger,
    private val takeShared: () -> String?,
) {
    private val scope = MainScope()
    private val channel = MethodChannel(messenger, "recipeflow/import")
    private var model: GenerativeModel? = null
    private var asking: Job? = null

    init {
        channel.setMethodCallHandler(::handle)
    }

    fun reportShared() = channel.invokeMethod("shared", null)

    fun close() {
        channel.setMethodCallHandler(null)
        scope.cancel()
        model?.close()
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takeShared" -> result.success(takeShared())
            "readPhoto" -> readPhoto(call.arguments as String, result)
            "aiStatus" -> run(result) { status() }
            "aiDownload" -> run(result) { download() }
            "aiAsk" -> asking = run(result) { ask(call.arguments as String) }
            "aiCancel" -> {
                asking?.cancel()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun run(result: MethodChannel.Result, action: suspend () -> Any?): Job = scope.launch {
        try {
            result.success(action())
        } catch (e: CancellationException) {
            result.error("cancelled", null, null)
            throw e
        } catch (e: Exception) {
            result.error("failed", e.javaClass.simpleName, null)
        }
    }

    private fun readPhoto(path: String, result: MethodChannel.Result) {
        val image = try {
            InputImage.fromFilePath(context, Uri.fromFile(File(path)))
        } catch (e: Exception) {
            result.error("failed", e.javaClass.simpleName, null)
            return
        }
        val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        recognizer.process(image)
            .addOnSuccessListener { text ->
                // No empty lines: a block is often one line, not a paragraph.
                result.success(text.textBlocks.joinToString("\n") { it.text })
            }
            .addOnFailureListener { result.error("failed", it.javaClass.simpleName, null) }
            .addOnCompleteListener { recognizer.close() }
    }

    private suspend fun status(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return "unavailable"
        return when (client().checkStatus()) {
            FeatureStatus.AVAILABLE -> "available"
            FeatureStatus.DOWNLOADABLE -> "downloadable"
            FeatureStatus.DOWNLOADING -> "downloading"
            else -> "unavailable"
        }
    }

    /** Android itself downloads the model; the app only asks for it. */
    private suspend fun download(): Boolean {
        var completed = false
        client().download().collect { status ->
            when (status) {
                is DownloadStatus.DownloadCompleted -> completed = true
                is DownloadStatus.DownloadFailed -> throw status.e
                else -> Unit
            }
        }
        return completed
    }

    private suspend fun ask(prompt: String): String {
        val answer = client().generateContent(
            generateContentRequest(TextPart(prompt)) {
                temperature = 0f
                candidateCount = 1
            },
        )
        return answer.candidates.first().text
    }

    private fun client() = model ?: Generation.getClient().also { model = it }
}
