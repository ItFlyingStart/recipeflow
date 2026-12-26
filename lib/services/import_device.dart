import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

/// Whether the phone has an AI model of its own, and whether it is ready.
enum AiStatus { unavailable, downloadable, downloading, available }

/// What importing a recipe needs from the phone. Everything happens on the
/// phone itself. Replaced by a fake in tests.
abstract interface class ImportDevice {
  /// The text in a photo; empty when there is none.
  Future<String> readPhoto(File photo);

  /// The text of a file that the user chooses, or null after cancelling.
  Future<String?> pickTextFile();

  Future<AiStatus> aiStatus();

  /// Asks Android to download the model. Finishes when that is done.
  Future<void> downloadAi();

  Future<String> askAi(String prompt);
  Future<void> cancelAi();

  /// Calls [onText] with every text that another app shares.
  Future<void> listen(void Function(String text) onText);
}

class AndroidImportDevice implements ImportDevice {
  static const _channel = MethodChannel('recipeflow/import');
  static const _maxFileSize = 2 * 1024 * 1024;

  @override
  Future<String> readPhoto(File photo) async =>
      await _channel.invokeMethod<String>('readPhoto', photo.path) ?? '';

  @override
  Future<String?> pickTextFile() async {
    // Phones do not agree on the type of subtitle files, so any file can be
    // chosen and the contents decide.
    final picked = await FilePicker.pickFile();
    if (picked == null) return null;
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in picked.readAsByteStream()) {
      bytes.add(chunk);
      if (bytes.length > _maxFileSize) throw const FormatException('Too large');
    }
    return decodeText(bytes.takeBytes());
  }

  @override
  Future<AiStatus> aiStatus() async {
    try {
      final status = await _channel.invokeMethod<String>('aiStatus');
      return AiStatus.values.byName(status!);
    } on Exception {
      // Whatever the reason, the app has to do without.
      return AiStatus.unavailable;
    }
  }

  @override
  Future<void> downloadAi() => _channel.invokeMethod('aiDownload');

  @override
  Future<String> askAi(String prompt) async =>
      await _channel.invokeMethod<String>('aiAsk', prompt) ?? '';

  @override
  Future<void> cancelAi() => _channel.invokeMethod('aiCancel');

  @override
  Future<void> listen(void Function(String text) onText) async {
    Future<void> take() async {
      final text = await _channel.invokeMethod<String>('takeShared');
      if (text != null && text.trim().isNotEmpty) onText(text);
    }

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'shared') await take();
    });
    try {
      await take();
    } on MissingPluginException {
      // Not on Android.
    }
  }
}

/// Reads a text file in UTF-8, or in the older encoding of many subtitles.
/// Throws a [FormatException] when it is no text.
String decodeText(List<int> bytes) {
  if (bytes.contains(0)) throw const FormatException('Not a text');
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}
