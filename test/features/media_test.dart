import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/app/media_view.dart';
import 'package:recipeflow/app/open_link.dart';
import 'package:recipeflow/app/providers.dart';
import 'package:recipeflow/data/cooking_repository.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/data/recipe_repository.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';
import 'package:recipeflow/services/media_store.dart';

import '../support.dart';

void main() {
  late AppDatabase db;
  late FakeMediaStore store;
  late FakeMediaPicker picker;
  late Recipe recipe;

  setUp(() async {
    db = memoryDatabase();
    store = FakeMediaStore();
    picker = FakeMediaPicker();
    recipe = fullRecipe()..media.clear();
    await RecipeRepository(db).save(recipe);
  });

  Future<void> open(WidgetTester tester) =>
      pumpApp(tester, db, mediaStore: store, mediaPicker: picker);

  Future<void> openEditor(WidgetTester tester) async {
    await open(tester);
    await tapOn(tester, find.text('Tomato soup'));
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String source, File? file) async {
    picker.next = file;
    await tapOn(tester, find.text('Add photo, video or link'));
    await tester.tap(find.text(source));
    await tester.pumpAndSettle();
  }

  Future<List<MediaRow>> rows() => (db.select(
    db.media,
  )..orderBy([(m) => OrderingTerm.asc(m.position)])).get();

  testWidgets('the first photo becomes the cover, which can change', (
    tester,
  ) async {
    await openEditor(tester);
    await pick(tester, 'Choose a photo', FakeFile('a.jpg', 1));
    await pick(tester, 'Take a photo', FakeFile('b.jpg', 1));
    await pick(tester, 'Choose a photo', FakeFile('c.jpg', 1));
    await pick(tester, 'Choose a photo', null);
    await tapOn(tester, find.byTooltip('Use as cover photo'));
    // Removing the cover hands it on to the first photo.
    await tapOn(tester, find.byTooltip('Remove').at(1));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      [for (final m in await rows()) (m.relativePath, m.isCover)],
      [('stored-a.jpg', true), ('stored-c.jpg', false)],
    );
    expect(store.files, {'stored-a.jpg', 'stored-c.jpg'});
  });

  testWidgets('discarding leaves no files behind', (tester) async {
    await openEditor(tester);
    await pick(tester, 'Choose a video', FakeFile('film.mp4', 1));
    expect(store.files, hasLength(1));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(store.files, isEmpty);
    expect(await rows(), isEmpty);
  });

  testWidgets('asks before adding a large video', (tester) async {
    await openEditor(tester);
    final large = FakeFile('film.mp4', MediaStore.largeVideo + 1);
    await pick(tester, 'Choose a video', large);
    expect(find.text('Add this large video?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.files, isEmpty);
    await pick(tester, 'Choose a video', large);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(store.files, hasLength(1));
  });

  testWidgets('a photo made while Android closed the app comes back', (
    tester,
  ) async {
    await RecipeRepository(db).saveDraft(recipe, isNew: false);
    picker.lost = FakeFile('lost.jpg', 1);
    await open(tester);
    // The unfinished edit, on top of the home screen.
    await tapOn(tester, find.text('Tomato soup'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await rows()).single.relativePath, 'stored-lost.jpg');
  });

  testWidgets('a step has its own media, which go with it', (tester) async {
    await openEditor(tester);
    await tapOn(tester, find.text('1. Simmer'));
    await pick(tester, 'Choose a video', FakeFile('stir.mp4', 1));
    await tapOn(tester, find.text('Add photo, video or link'));
    await tester.tap(find.text('Add a link'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'https://'),
      'http://youtu.be/x',
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.textContaining('https://'), findsWidgets);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'https://'),
      'https://youtu.be/x',
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      [for (final m in await rows()) (m.kind, m.stepId, m.url)],
      [
        (MediaKind.video, recipe.steps.first.id, null),
        (MediaKind.link, recipe.steps.first.id, 'https://youtu.be/x'),
      ],
    );

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byTooltip('Delete: Simmer'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(await rows(), isEmpty);
    expect(store.files, isEmpty);
  });

  testWidgets('offers to copy a link that cannot be opened', (tester) async {
    final opened = <Uri>[];
    var works = true;
    await pumpApp(
      tester,
      db,
      overrides: [
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return works;
        }),
      ],
    );
    await tapOn(tester, find.text('Tomato soup'));
    await tapOn(tester, find.text('Source: example.com'));
    expect(opened.single.toString(), 'https://example.com/soup');
    expect(find.text('Copy'), findsNothing);
    works = false;
    await tapOn(tester, find.text('Source: example.com'));
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('a photo that is gone shows a placeholder', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mediaStoreProvider.overrideWithValue(store)],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: StoredPhoto(name: 'gone.jpg', missing: Text('missing')),
        ),
      ),
    );
    for (var i = 0; i < 20 && find.text('missing').evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(find.text('missing'), findsOneWidget);
  });

  test('files of drafts and the active session are in use', () async {
    final repository = RecipeRepository(db);
    RecipeMedia photo(String file) =>
        RecipeMedia(kind: MediaKind.photo, file: file);
    await repository.save(recipe.copy()..media = [photo('cooking.jpg')]);
    await CookingRepository(db).start((await repository.load(recipe.id))!);
    await repository.save(recipe.copy()..media = [photo('saved.jpg')]);
    await repository.saveDraft(
      recipe.copy()..media = [photo('draft.jpg')],
      isNew: false,
    );
    expect(await repository.usedFiles(), {
      'cooking.jpg',
      'saved.jpg',
      'draft.jpg',
    });
  });
}
