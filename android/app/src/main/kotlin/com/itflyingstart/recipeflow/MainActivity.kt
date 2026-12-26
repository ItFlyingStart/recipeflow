package com.itflyingstart.recipeflow

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var importBridge: ImportBridge? = null

    /** Text shared by another app, until the Flutter side asks for it. */
    private var shared: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // A restored activity still has the intent it was once started with.
        if (savedInstanceState == null) shared = sharedText(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        importBridge = ImportBridge(this, flutterEngine.dartExecutor.binaryMessenger) {
            shared.also { shared = null }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        shared = sharedText(intent) ?: return
        importBridge?.reportShared()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        importBridge?.close()
        importBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun sharedText(intent: Intent?): String? {
        val fromHistory = (intent?.flags ?: 0) and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (intent?.action != Intent.ACTION_SEND || intent.type != "text/plain" || fromHistory) return null
        return intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()?.take(MAX_SHARED)
    }

    private companion object {
        const val MAX_SHARED = 100_000
    }
}
