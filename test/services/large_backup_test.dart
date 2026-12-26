import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipeflow/data/backup_format.dart';
import 'package:recipeflow/domain/app_settings.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';

const _megabyte = 1024 * 1024;

void main() {
  test('a 500 MB video is never held in memory', () async {
    final root = Directory.systemTemp.createTempSync('recipeflow');
    addTearDown(() => root.deleteSync(recursive: true));
    final video = File(p.join(root.path, 'video.mp4'));
    final random = Random(1);
    final block = Uint8List.fromList(
      List.generate(_megabyte, (_) => random.nextInt(256)),
    );
    final sink = video.openSync(mode: FileMode.write);
    for (var i = 0; i < 500; i++) {
      block[0] = i;
      sink.writeFromSync(block);
    }
    sink.closeSync();
    final recipe = Recipe(
      originalLocale: 'en',
      title: LocalText(en: 'Large'),
      media: [RecipeMedia(kind: MediaKind.video, file: 'video.mp4')],
    );

    final before = ProcessInfo.maxRss;
    final zip = p.join(root.path, 'backup.zip');
    await writeBackup(
      zip,
      BackupContents(
        createdAt: DateTime(2026),
        recipes: [recipe],
        drafts: [],
        sessions: [],
        shopping: [],
        settings: const AppSettings(),
      ),
      {'video.mp4': video.path},
    );
    final folder = Directory(p.join(root.path, 'unpacked'))..createSync();
    readBackup(zip, folder.path, const BackupLimits());
    final used = (ProcessInfo.maxRss - before) / _megabyte;
    printOnFailure('Used $used MB');
    // Usually about 50, whatever the size of the video, but memory that is no
    // longer used may be freed late: 138 was seen on GitHub.
    expect(used, lessThan(250));
    expect(
      File(p.join(folder.path, 'video.mp4')).lengthSync(),
      500 * _megabyte,
    );
  });
}
