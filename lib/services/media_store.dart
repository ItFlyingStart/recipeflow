import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Keeps photos and videos in [directory].
///
/// Files are stored as soon as they are chosen, so that an interrupted edit
/// can be continued. [cleanUp] removes the ones that no recipe uses.
class MediaStore {
  MediaStore(this.directory);

  /// The user is asked before adding a longer video.
  static const largeVideo = 200 * 1024 * 1024;

  final Directory directory;

  File file(String name) => File(p.join(directory.path, p.basename(name)));

  /// Copies a photo without its metadata, such as the place where it was
  /// taken. Returns its new name.
  Future<String> addPhoto(File source) async {
    final path = source.path;
    final (bytes, extension) = await Isolate.run(
      () => stripMetadata(File(path).readAsBytesSync()),
    );
    return _add(extension, (target) => target.writeAsBytes(bytes, flush: true));
  }

  /// Copies a video as it is and returns its new name.
  Future<String> addVideo(File source) {
    final extension = p.extension(source.path).toLowerCase();
    return _add(
      RegExp(r'^\.\w{2,4}$').hasMatch(extension) ? extension : '.mp4',
      (target) => source.copy(target.path),
    );
  }

  /// Stores a file of the app itself under its own name.
  Future<void> addBytes(String name, Uint8List bytes) async {
    await directory.create(recursive: true);
    await file(name).writeAsBytes(bytes, flush: true);
  }

  Future<String> _add(
    String extension,
    Future<void> Function(File target) write,
  ) async {
    await directory.create(recursive: true);
    final target = file('${const Uuid().v4()}$extension');
    try {
      await write(target);
    } on FileSystemException {
      // Half a file is no use, for example when the storage is full.
      if (await target.exists()) await target.delete();
      rethrow;
    }
    return p.basename(target.path);
  }

  /// Deletes every file that is not in [used]. Does nothing when a damaged
  /// database was set aside, as that may be the only place that lists them.
  Future<void> cleanUp(Set<String> used) async {
    if (!await directory.exists()) return;
    if (await directory.parent.list().any(
      (entry) => p.basename(entry.path).contains('.damaged-'),
    )) {
      return;
    }
    await for (final entry in directory.list()) {
      if (entry is! File || used.contains(p.basename(entry.path))) continue;
      try {
        await entry.delete();
      } on FileSystemException {
        // In use; the next time will do.
      }
    }
  }
}

/// Returns the image without metadata and its file extension. JPEG pixels are
/// left as they are; only the orientation is kept.
(Uint8List, String) stripMetadata(Uint8List bytes) {
  if (img.JpegDecoder().isValidFile(bytes)) {
    final original = img.decodeJpgExif(bytes);
    final kept = img.ExifData();
    if (original != null && original.imageIfd.hasOrientation) {
      kept.imageIfd.orientation = original.imageIfd.orientation;
    }
    final clean = original == null ? bytes : img.injectJpgExif(bytes, kept);
    if (clean != null) return (clean, '.jpg');
  }
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Unsupported image');
  final upright = img.bakeOrientation(decoded)..exif = img.ExifData();
  return upright.hasAlpha
      ? (img.encodePng(upright), '.png')
      : (img.encodeJpg(upright, quality: 85), '.jpg');
}
