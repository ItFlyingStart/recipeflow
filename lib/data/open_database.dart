import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Opens the user's own data in [directory].
///
/// A damaged file is set aside rather than deleted, and [onDamaged] is called
/// with its new path. The app then starts with no recipes instead of
/// refusing to open.
QueryExecutor openUserDatabase(
  Future<Directory> Function() directory, {
  void Function(String path)? onDamaged,
}) => LazyDatabase(() async {
  final folder = await directory();
  await folder.create(recursive: true);
  final file = File(p.join(folder.path, 'recipeflow.sqlite'));
  if (file.existsSync() && !_isHealthy(file)) {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final aside = '${file.path}.damaged-$stamp';
    for (final suffix in ['-wal', '-shm', '-journal', '']) {
      final part = File('${file.path}$suffix');
      if (part.existsSync()) part.renameSync('$aside$suffix');
    }
    onDamaged?.call(aside);
  }
  return NativeDatabase.createInBackground(file);
});

bool _isHealthy(File file) {
  Database? database;
  try {
    database = sqlite3.open(file.path);
    return database.select('PRAGMA quick_check(1)').single.values.single ==
        'ok';
  } on SqliteException catch (e) {
    // Only these codes mean damage. Anything else, such as a full disk or a
    // locked file, must not cost the user their recipes.
    if (e.resultCode == SqlError.SQLITE_CORRUPT ||
        e.resultCode == SqlError.SQLITE_NOTADB) {
      return false;
    }
    rethrow;
  } finally {
    database?.close();
  }
}
