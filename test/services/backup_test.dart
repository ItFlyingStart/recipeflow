import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipeflow/data/backup_format.dart';
import 'package:recipeflow/data/backup_repository.dart';
import 'package:recipeflow/data/cooking_repository.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/data/recipe_repository.dart';
import 'package:recipeflow/data/settings_repository.dart';
import 'package:recipeflow/data/shopping_repository.dart';
import 'package:recipeflow/domain/app_settings.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';
import 'package:recipeflow/domain/shopping.dart';
import 'package:recipeflow/services/backup_service.dart';
import 'package:recipeflow/services/cooking_service.dart';
import 'package:recipeflow/services/media_store.dart';

import '../support.dart';

/// One phone: a database and a media folder.
class _Phone {
  _Phone(Directory root)
    : store = MediaStore(Directory(p.join(root.path, 'media'))) {
    store.directory.createSync(recursive: true);
  }

  final AppDatabase db = memoryDatabase();
  final MediaStore store;
  final notifications = FakeNotifications();
  late final repository = BackupRepository(db);
  late final cooking = CookingService(
    CookingRepository(db),
    notifications,
    FakeBell(),
  );

  BackupService service([BackupLimits limits = const BackupLimits()]) =>
      BackupService(
        repository,
        store,
        cooking,
        FakeBackupFiles(),
        limits: limits,
      );

  /// Everything it holds, as text to compare.
  Future<String> contents() async {
    final data = await repository.read();
    return jsonEncode([
      for (final r in data.recipes) r.toJson(),
      for (final d in data.drafts) [d.isNew, d.recipe.toJson()],
      for (final s in data.sessions) s.toJson(),
      for (final i in data.shopping) i.toJson(),
      data.settings.languageCode,
      data.settings.theme.name,
      data.settings.textSize.name,
      for (final f in store.directory.listSync().cast<File>())
        [p.basename(f.path), base64Encode(f.readAsBytesSync())],
    ]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late _Phone old;
  late _Phone fresh;
  late File zip;
  late Recipe soup;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('recipeflow');
    old = _Phone(Directory(p.join(root.path, 'old')));
    fresh = _Phone(Directory(p.join(root.path, 'new')));
    zip = File(p.join(root.path, 'backup.zip'));

    final recipes = RecipeRepository(old.db);
    soup = fullRecipe(titleNl: 'Tomatensoep')..favourite = true;
    soup.media.add(
      RecipeMedia(
        kind: MediaKind.video,
        file: 'stir.mp4',
        stepId: soup.steps.first.id,
      ),
    );
    old.store.file('cover.jpg').writeAsBytesSync(List.filled(5000, 7));
    old.store.file('stir.mp4').writeAsBytesSync([1, 2, 3]);
    await recipes.save(soup);
    final cooking = CookingRepository(old.db);
    await cooking.start(soup, portions: 4);
    var session = (await cooking.active())!;
    await cooking.setChecked(session.id, soup.prepItems.first.id, true);
    await cooking.complete(session.id, rating: 5, notes: 'Lovely');
    await cooking.start(soup);
    session = (await cooking.active())!;
    await cooking.setStep(session.id, 1);
    await cooking.addTimer(session.id, 'Soup', const Duration(minutes: 5));
    await recipes.saveDraft(
      fullRecipe(title: 'Half done')..media.clear(),
      isNew: true,
    );
    await ShoppingRepository(old.db)
        .addAll(itemsFor(soup, soup.ingredients, 'en'));
    await SettingsRepository(old.db).setLanguage('nl');
    await SettingsRepository(old.db).setTheme(ThemeChoice.dark);
  });
  tearDown(() {
    old.cooking.dispose();
    fresh.cooking.dispose();
    root.deleteSync(recursive: true);
  });

  Future<void> restore() async {
    final service = fresh.service();
    await service.replace(await service.prepare(zip));
  }

  test('restores exactly what was saved', () async {
    final (_, missing) = await old.service().write(zip);
    expect(missing, 0);
    await restore();
    expect(await fresh.contents(), await old.contents());
    // Running timers are left out on purpose.
    expect(await CookingRepository(fresh.db).timers(), isEmpty);
  });

  test('replacing removes everything else, and its timers', () async {
    await old.service().write(zip);
    final other = fullRecipe(title: 'Other')..media.clear();
    await RecipeRepository(fresh.db).save(other);
    await fresh.cooking.startSession(other);
    final session = (await CookingRepository(fresh.db).active())!;
    final timer = await CookingRepository(fresh.db)
        .addTimer(session.id, 'Other', const Duration(hours: 1));
    fresh.notifications.planned[timer.notificationId] = DateTime(2030);
    await ShoppingRepository(fresh.db).save(ShoppingItem(name: 'Other'));
    await restore();
    expect(await fresh.contents(), await old.contents());
    expect(fresh.notifications.planned, isEmpty);
  });

  test('reports missing files and still restores', () async {
    old.store.file('stir.mp4').deleteSync();
    final (_, missing) = await old.service().write(zip);
    expect(missing, 1);
    final service = fresh.service();
    final prepared = await service.prepare(zip);
    expect(prepared.contents.missingMedia, {'stir.mp4'});
    await service.replace(prepared);
    expect(fresh.store.file('cover.jpg').existsSync(), isTrue);
  });

  group('merging', () {
    Future<List<Recipe>> merge(ConflictChoice choice) async {
      final service = fresh.service();
      final prepared = await service.prepare(zip);
      expect(prepared.conflicts, 1);
      await service.merge(
        prepared,
        conflicts: choice,
        copyTitle: (title) => '$title (copy)',
      );
      return (await fresh.repository.read()).recipes;
    }

    setUp(() async {
      await old.service().write(zip);
      await RecipeRepository(fresh.db).save(soup.copy()..title.en = 'My soup');
      await RecipeRepository(fresh.db).save(fullRecipe(title: 'Bread'));
    });

    test('keeps mine', () async {
      final recipes = await merge(ConflictChoice.keepMine);
      expect(
        recipes.map((r) => r.title.en),
        unorderedEquals(['My soup', 'Bread']),
      );
      final data = await fresh.repository.read();
      expect(data.sessions.single.notes, 'Lovely');
      expect(data.shopping, hasLength(2));
      expect(data.settings.languageCode, isNull);
      // Doing it again adds nothing.
      await merge(ConflictChoice.keepMine);
      final again = await fresh.repository.read();
      expect(again.sessions, hasLength(1));
      expect(again.shopping, hasLength(2));
    });

    test('uses the backup', () async {
      final recipes = await merge(ConflictChoice.useBackup);
      expect(
        recipes.map((r) => r.title.en),
        unorderedEquals(['Tomato soup', 'Bread']),
      );
    });

    test('keeps both', () async {
      final recipes = await merge(ConflictChoice.keepBoth);
      expect(
        recipes.map((r) => r.title.en),
        unorderedEquals(['My soup', 'Bread', 'Tomato soup (copy)']),
      );
    });
  });

  group('refuses', () {
    late Map<String, List<int>> files;

    setUp(() async {
      await old.service().write(zip);
      files = {
        for (final f in ZipDecoder().decodeBytes(zip.readAsBytesSync()))
          f.name: f.readBytes()!,
      };
      final kept = fullRecipe(title: 'Kept')..media.clear();
      await RecipeRepository(fresh.db).save(kept);
    });

    void pack() {
      final archive = Archive();
      files.forEach((name, bytes) {
        archive.addFile(ArchiveFile.bytes(name, bytes));
      });
      zip.writeAsBytesSync(ZipEncoder().encodeBytes(archive));
    }

    Future<void> expectRefused([
      Matcher matcher = const TypeMatcher<InvalidBackupException>(),
      BackupLimits limits = const BackupLimits(),
    ]) async {
      final before = await fresh.contents();
      await expectLater(fresh.service(limits).prepare(zip), throwsA(matcher));
      expect(await fresh.contents(), before);
      // Nothing may be written outside the working folder.
      expect(
        root
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.contains('evil')),
        isEmpty,
      );
    }

    void change(String name, Object? Function(dynamic json) edit) {
      files[name] = utf8.encode(
        jsonEncode(edit(jsonDecode(utf8.decode(files[name]!)))),
      );
      pack();
    }

    test('a file that is not a zip', () async {
      zip.writeAsStringSync('hello');
      await expectRefused();
    });

    test('half a file', () async {
      final bytes = zip.readAsBytesSync();
      zip.writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
      await expectRefused();
    });

    test('a damaged photo', () async {
      final bytes = zip.readAsBytesSync();
      // The middle of the photo: 5000 times the same byte.
      var run = 0;
      final at = Iterable<int>.generate(bytes.length).firstWhere((i) {
        run = bytes[i] == 7 ? run + 1 : 0;
        return run == 1000;
      });
      bytes[at] = 8;
      zip.writeAsBytesSync(bytes);
      await expectRefused();
    });

    test('another app', () async {
      change('manifest.json', (json) => {...json as Map, 'format': 'other'});
      await expectRefused();
    });

    test('a newer version', () async {
      change('manifest.json', (json) => {...json as Map, 'version': 99});
      await expectRefused(isA<NewerBackupException>());
    });

    test('a missing photo that was not reported', () async {
      files.remove('media/cover.jpg');
      pack();
      await expectRefused();
    });

    test('paths outside the media folder', () async {
      for (final name in [
        '../evil.jpg',
        r'..\evil.jpg',
        '/evil.jpg',
        'C:evil.jpg',
      ]) {
        files['media/$name'] = [1];
        change('recipes.json', (json) {
          ((json as List).first as Map)['media'] = [
            {'id': 'x', 'kind': 'photo', 'file': name},
          ];
          return json;
        });
        await expectRefused();
      }
    });

    test('unknown values and references, and double ids', () async {
      final original = files['recipes.json']!;
      for (final edit in <void Function(Map<String, dynamic>)>[
        (r) => r['category'] = 'poison',
        (r) => r['title'] = 5,
        (r) => ((r['steps'] as List).first as Map)['ingredientIds'] = ['nope'],
        (r) => ((r['media'] as List).last as Map)['stepId'] = 'nope',
      ]) {
        files['recipes.json'] = original;
        change('recipes.json', (json) {
          edit((json as List).first as Map<String, dynamic>);
          return json;
        });
        await expectRefused();
      }
      files['recipes.json'] = original;
      change('recipes.json', (json) => [...json as List, json.first]);
      await expectRefused();
      files['recipes.json'] = original;
      change('sessions.json', (json) {
        ((json as List).first as Map)['rating'] = 99;
        return json;
      });
      await expectRefused();
    });

    test('more than the limits allow', () async {
      await expectRefused(
        const TypeMatcher<InvalidBackupException>(),
        const BackupLimits(totalBytes: 4000),
      );
      await expectRefused(
        const TypeMatcher<InvalidBackupException>(),
        const BackupLimits(dataBytes: 100),
      );
      await expectRefused(
        const TypeMatcher<InvalidBackupException>(),
        const BackupLimits(entries: 3),
      );
    });

    test('and keeps everything when storing fails', () async {
      final service = fresh.service();
      final prepared = await service.prepare(zip);
      // Clashes with a step that already exists in another recipe.
      final clash = fullRecipe(title: 'Clash')..media.clear();
      await RecipeRepository(fresh.db).save(clash);
      prepared.contents.recipes.first.steps.first.id = clash.steps.first.id;
      prepared.contents.recipes.first.media.clear();
      final before = await fresh.contents();
      await expectLater(
        service.merge(
          prepared,
          conflicts: ConflictChoice.keepMine,
          copyTitle: (t) => t,
        ),
        throwsException,
      );
      final after = await fresh.repository.read();
      expect(after.recipes, hasLength(2));
      expect(before, contains('Clash'));
      expect(after.sessions, isEmpty);
    });
  });
}
