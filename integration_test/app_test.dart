import 'dart:io';
import 'dart:ui' show ImageByteFormat, PictureRecorder;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:recipeflow/app/app.dart';
import 'package:recipeflow/app/providers.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/data/open_database.dart';
import 'package:recipeflow/domain/import/recipe_text.dart';
import 'package:recipeflow/services/backup_service.dart';
import 'package:recipeflow/services/import_device.dart';
import 'package:recipeflow/services/media_store.dart';

/// Keeps the backup in a file instead of asking where to put it.
class _Files implements BackupFiles {
  _Files(this._file);

  final File _file;

  @override
  Future<bool> save(File backup, String name) async {
    await backup.copy(_file.path);
    return true;
  }

  @override
  Future<bool> open(File target) async {
    await _file.copy(target.path);
    return true;
  }
}

/// The whole app on a real device, with its own folder, so that it never
/// touches the recipes of the user.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the phone reads a photo and reports on its AI', (tester) async {
    final photo = File(p.join(Directory.systemTemp.path, 'import_test.png'));
    addTearDown(() => photo.deleteSync());
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..drawColor(Colors.white, BlendMode.src);
    TextPainter(
        text: const TextSpan(
          text: 'Ingredients\n200 g pasta\nMethod\nBoil the pasta.',
          style: TextStyle(color: Colors.black, fontSize: 48),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(40, 40));
    final image = await recorder.endRecording().toImage(800, 400);
    final png = await image.toByteData(format: ImageByteFormat.png);
    await photo.writeAsBytes(png!.buffer.asUint8List());

    final device = AndroidImportDevice();
    final recipe = readRecipes(
      await device.readPhoto(photo),
      language: 'en',
    ).single;
    expect(recipe.ingredients.single.quantity, 200);
    expect(recipe.steps.single.instruction.en, 'Boil the pasta.');
    expect(AiStatus.values, contains(await device.aiStatus()));
  });

  testWidgets('create, cook, shop, back up, wipe and restore', (tester) async {
    final root = Directory.systemTemp.createTempSync('recipeflow');
    addTearDown(() => root.deleteSync(recursive: true));

    Future<AppDatabase> open(String phone) async {
      final folder = Directory(p.join(root.path, phone))..createSync();
      final db = AppDatabase(
        openUserDatabase(() async => folder, onDamaged: (_) => fail('damaged')),
      );
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(phone),
          overrides: [
            databaseProvider.overrideWithValue(db),
            mediaStoreProvider.overrideWithValue(
              MediaStore(Directory(p.join(folder.path, 'media'))),
            ),
            backupFilesProvider.overrideWithValue(
              _Files(File(p.join(root.path, 'backup.zip'))),
            ),
          ],
          child: const RecipeFlowApp(),
        ),
      );
      await tester.pumpAndSettle();
      return db;
    }

    Future<void> until(Finder finder) async {
      for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        finder,
        findsWidgets,
        reason:
            'On screen: ${[for (final text in tester.widgetList<Text>(find.byType(Text))) text.data]}',
      );
    }

    Future<void> tap(Finder finder) async {
      await until(finder);
      // Closes the keyboard: a focused field scrolls itself back into view.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      await tester.tap(finder.first);
      await tester.pumpAndSettle();
    }

    Future<void> type(String label, String text) async {
      await until(find.widgetWithText(TextFormField, label));
      await tester.enterText(find.widgetWithText(TextFormField, label), text);
      await tester.pumpAndSettle();
    }

    Future<void> showBackup() => tester.scrollUntilVisible(
      find.text('Restore a backup'),
      200,
      scrollable: find.byType(Scrollable).last,
    );

    final first = await open('first');
    // Create.
    await tap(find.text('Add sample recipes'));
    await until(find.text('Tomato pasta'));
    await tap(find.byType(FloatingActionButton));
    await type('Title', 'Toast');
    await tap(find.text('Add ingredient'));
    await type('Name', 'Bread');
    await tap(find.text('Done'));
    await tap(find.text('Add step'));
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Toast the bread.',
    );
    await tap(find.text('Done'));
    await tap(find.text('Save'));
    // Shop.
    await tap(find.text('Add to shopping list'));
    await tap(find.text('Add 1 item'));
    // Cook.
    await tap(find.text('Start cooking'));
    await tap(find.byType(CheckboxListTile));
    await tap(find.text('Start with step 1'));
    await until(find.text('Toast the bread.'));
    await tap(find.text('Finish'));
    await tap(find.byTooltip('5 stars'));
    await tap(find.text('Save and close'));
    await tap(find.byType(BackButton));
    // Back up.
    await tap(find.text('Settings'));
    await showBackup();
    await tap(find.text('Make a backup'));
    await tap(find.text('Continue'));
    await until(find.text('Backup saved.'));
    final saved = await first.select(first.sessions).get();
    await tester.pumpWidget(const SizedBox());
    await first.close();

    // Another phone.
    final second = await open('second');
    await until(find.text('Add sample recipes'));
    await tap(find.text('Settings'));
    await showBackup();
    await tap(find.text('Restore a backup'));
    await tap(find.text('Replace everything'));
    await tap(find.byType(FilledButton));
    await tap(find.text('Replace'));
    await until(find.text('The backup has been restored.'));
    expect(await second.select(second.recipes).get(), hasLength(7));
    expect(await second.select(second.sessions).get(), saved);
    expect(await second.select(second.shoppingItems).get(), hasLength(1));
    // The photos of the samples.
    expect(
      Directory(p.join(root.path, 'second', 'media')).listSync(),
      hasLength(9),
    );
    await tester.pumpWidget(const SizedBox());
    await second.close();
  });
}
