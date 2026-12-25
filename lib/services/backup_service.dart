import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../data/backup_format.dart';
import '../data/backup_repository.dart';
import 'cooking_service.dart';
import 'media_store.dart';

/// Lets the user choose where a backup goes or comes from. Replaced by a fake
/// in tests.
abstract interface class BackupFiles {
  /// Returns false when the user cancels.
  Future<bool> save(File backup, String name);

  /// Copies the chosen file to [target]. Returns false when the user cancels.
  Future<bool> open(File target);
}

class DeviceBackupFiles implements BackupFiles {
  @override
  Future<bool> save(File backup, String name) async =>
      await FilePicker.saveFileFromStream(
        fileName: name,
        mimeType: 'application/zip',
        data: backup.openRead().map(Uint8List.fromList),
      ) !=
      null;

  @override
  Future<bool> open(File target) async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    if (picked == null) return false;
    await picked.readAsByteStream().cast<List<int>>().pipe(target.openWrite());
    return true;
  }
}

/// A checked backup, with its photos and videos unpacked.
class PreparedBackup {
  const PreparedBackup({required this.contents, required this.conflicts});

  final BackupContents contents;

  /// Recipes that differ from the ones on this phone.
  final int conflicts;
}

class BackupService {
  BackupService(
    this._repository,
    this._media,
    this._cooking,
    this._files, {
    this.limits = const BackupLimits(),
  });

  final BackupRepository _repository;
  final MediaStore _media;
  final CookingService _cooking;
  final BackupFiles _files;
  final BackupLimits limits;

  /// Next to the media, so that unpacked files can be moved instead of copied.
  Directory get _work =>
      Directory(p.join(_media.directory.parent.path, 'backup-work'));

  Directory get _unpacked => Directory(p.join(_work.path, 'media'));

  /// Makes a backup and lets the user save it. Returns how many photos and
  /// videos were missing, or null when the user cancelled.
  Future<int?> export() async {
    try {
      await _startWork();
      final file = File(p.join(_work.path, 'backup.zip'));
      final (contents, missing) = await write(file);
      final date = contents.createdAt.toIso8601String().substring(0, 10);
      return await _files.save(file, 'recipe-flow-$date.zip') ? missing : null;
    } finally {
      await discard();
    }
  }

  /// Writes a backup to [target].
  Future<(BackupContents, int missing)> write(File target) async {
    final data = await _repository.read();
    final media = <String, String>{};
    final missing = <String>{};
    for (final name in data.media) {
      final file = _media.file(name);
      await file.exists() ? media[name] = file.path : missing.add(name);
    }
    final contents = BackupContents(
      createdAt: data.createdAt,
      recipes: data.recipes,
      drafts: data.drafts,
      sessions: data.sessions,
      shopping: data.shopping,
      settings: data.settings,
      missingMedia: missing,
    );
    final path = target.path;
    await Isolate.run(() => writeBackup(path, contents, media));
    return (contents, missing.length);
  }

  /// Lets the user choose a backup and checks it. Returns null when cancelled.
  Future<PreparedBackup?> pick() async {
    try {
      await _startWork();
      final file = File(p.join(_work.path, 'backup.zip'));
      if (!await _files.open(file)) return null;
      final prepared = await prepare(file);
      await file.delete();
      return prepared;
    } catch (_) {
      await discard();
      rethrow;
    }
  }

  /// Checks [file] and unpacks its media, without touching any current data.
  Future<PreparedBackup> prepare(File file) async {
    await _unpacked.create(recursive: true);
    final (path, folder, limits) = (file.path, _unpacked.path, this.limits);
    final contents = await Isolate.run(() => readBackup(path, folder, limits));
    return PreparedBackup(
      contents: contents,
      conflicts: await _repository.countConflicts(contents),
    );
  }

  Future<void> replace(PreparedBackup backup) => _restore(() async {
    final timers = await _cooking.runningTimers();
    await _repository.replace(backup.contents);
    await _cooking.forget(timers);
  });

  Future<void> merge(
    PreparedBackup backup, {
    required ConflictChoice conflicts,
    required String Function(String title) copyTitle,
  }) => _restore(
    () => _repository.merge(
      backup.contents,
      conflicts: conflicts,
      copyTitle: copyTitle,
    ),
  );

  /// Moves the media first: files that nothing uses do no harm if [change]
  /// fails, and are cleaned up later.
  Future<void> _restore(Future<void> Function() change) async {
    try {
      await _media.directory.create(recursive: true);
      if (await _unpacked.exists()) {
        await for (final file in _unpacked.list()) {
          // Names are unique, so a file with the same name is the same file.
          final target = _media.file(p.basename(file.path));
          if (!await target.exists()) await file.rename(target.path);
        }
      }
      await change();
    } finally {
      await discard();
    }
  }

  Future<void> _startWork() async {
    await discard();
    await _unpacked.create(recursive: true);
  }

  /// Deletes the working files.
  Future<void> discard() async {
    if (await _work.exists()) await _work.delete(recursive: true);
  }
}
