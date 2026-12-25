import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/data/open_database.dart';
import 'package:recipeflow/data/settings_repository.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('recipeflow'));
  tearDown(() => folder.deleteSync(recursive: true));

  test('data survives a restart', () async {
    var db = AppDatabase(openUserDatabase(() async => folder));
    await SettingsRepository(db).setLanguage('nl');
    await db.close();
    db = AppDatabase(
      openUserDatabase(
        () async => folder,
        onDamaged: (_) => fail('the file is healthy'),
      ),
    );
    expect((await SettingsRepository(db).watch().first).languageCode, 'nl');
    await db.close();
  });

  test('a damaged file is kept aside and the app starts fresh', () async {
    final file = File('${folder.path}/recipeflow.sqlite')
      ..writeAsStringSync('this is not a database, but it is long enough' * 50);
    final before = file.readAsBytesSync();
    String? aside;
    final db = AppDatabase(
      openUserDatabase(() async => folder, onDamaged: (path) => aside = path),
    );
    await SettingsRepository(db).setLanguage('en');
    expect((await SettingsRepository(db).watch().first).languageCode, 'en');
    expect(File(aside!).readAsBytesSync(), before);
    await db.close();
  });
}
