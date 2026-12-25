import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Lets the user choose or make a photo or video. Each returns null when the
/// user cancels.
abstract interface class MediaPicker {
  Future<File?> photo({required bool camera});
  Future<File?> video({required bool camera});

  /// The photo or video from a pick during which Android closed the app.
  Future<({File file, bool isVideo})?> recoverLost();

  /// Deletes the copies that picking leaves behind.
  Future<void> clearTemporary();
}

class DeviceMediaPicker implements MediaPicker {
  final _picker = ImagePicker();

  static ImageSource _source(bool camera) =>
      camera ? ImageSource.camera : ImageSource.gallery;

  @override
  Future<File?> photo({required bool camera}) async {
    final picked = await _picker.pickImage(
      source: _source(camera),
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    return picked == null ? null : File(picked.path);
  }

  @override
  Future<File?> video({required bool camera}) async {
    final picked = await _picker.pickVideo(source: _source(camera));
    return picked == null ? null : File(picked.path);
  }

  @override
  Future<({File file, bool isVideo})?> recoverLost() async {
    if (!Platform.isAndroid) return null;
    final lost = await _picker.retrieveLostData();
    final path = lost.files?.firstOrNull?.path;
    if (path == null) return null;
    return (file: File(path), isVideo: lost.type == RetrieveType.video);
  }

  @override
  Future<void> clearTemporary() async {
    final directory = await getTemporaryDirectory();
    if (!await directory.exists()) return;
    await for (final entry in directory.list()) {
      try {
        await entry.delete(recursive: true);
      } on FileSystemException {
        // In use; the next time will do.
      }
    }
  }
}
