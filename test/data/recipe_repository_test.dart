import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/data/recipe_repository.dart';
import 'package:recipeflow/data/samples.dart';
import 'package:recipeflow/domain/library.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';

import '../support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late RecipeRepository repository;
  setUp(() => repository = RecipeRepository(db = memoryDatabase()));

  test('loads what was saved', () async {
    final recipe = fullRecipe();
    // The database keeps whole seconds.
    await withClock(
      Clock.fixed(DateTime(2026, 5)),
      () => repository.save(recipe),
    );
    final loaded = await repository.load(recipe.id);
    expect(jsonEncode(loaded!.toJson()), jsonEncode(recipe.toJson()));
    expect(await repository.load('unknown'), isNull);
  });

  test('saving again keeps history, favourite and creation date', () async {
    final recipe = fullRecipe();
    await withClock(
      Clock.fixed(DateTime(2026, 5, 1)),
      () => repository.save(recipe),
    );
    await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            id: 'c',
            recipeId: recipe.id,
            recipeRevision: 1,
            snapshot: '{}',
            status: SessionStatus.completed,
            startedAt: DateTime(2026, 5, 2),
            completedAt: Value(DateTime(2026, 5, 2)),
          ),
        );
    await repository.setFavourite(recipe.id, true);
    recipe
      ..steps = [recipe.steps.last]
      ..media.clear()
      ..ingredients = recipe.ingredients.reversed.toList();
    await repository.save(recipe);

    final loaded = (await repository.load(recipe.id))!;
    expect(loaded.revision, 2);
    expect(loaded.createdAt, DateTime(2026, 5, 1));
    expect(loaded.favourite, isTrue);
    expect(loaded.steps, hasLength(1));
    expect(loaded.ingredients.first.name.en, 'Salt');
    final summary = (await repository.watchSummaries().first).single;
    expect(summary.lastCooked, DateTime(2026, 5, 2));
    expect(summary.minutes, 30);
  });

  test('a recipe that cannot be saved changes nothing', () async {
    final recipe = fullRecipe();
    await repository.save(recipe);
    final broken = recipe.copy()
      ..title = LocalText(en: 'Broken')
      ..steps.first.ingredientIds.add('unknown');
    await expectLater(repository.save(broken), throwsException);
    expect((await repository.load(recipe.id))!.title.en, 'Tomato soup');
    expect((await repository.load(recipe.id))!.steps, hasLength(2));
  });

  test('drafts stay apart from the recipe until it is saved', () async {
    final recipe = fullRecipe();
    await repository.save(recipe);
    final edit = recipe.copy()..title = LocalText(en: 'Edited');
    await repository.saveDraft(edit, isNew: false);
    expect((await repository.load(recipe.id))!.title.en, 'Tomato soup');
    final draft = await repository.loadDraft(recipe.id);
    expect((draft!.recipe.title.en, draft.isNew), ('Edited', false));
    await repository.save(draft.recipe);
    expect(await repository.loadDraft(recipe.id), isNull);
    expect((await repository.load(recipe.id))!.title.en, 'Edited');
  });

  test('samples are added once', () async {
    await addSamples(repository, FakeMediaStore(), rootBundle);
    await repository.delete('sample-pancakes');
    await addSamples(repository, FakeMediaStore(), rootBundle);
    expect(await repository.watchSummaries().first, hasLength(6));
  });

  test('a thousand recipes stay fast to list and search', () async {
    await db.transaction(() async {
      for (var i = 0; i < 1000; i++) {
        await repository.write(fullRecipe(title: 'Recipe $i').withNewIds());
      }
    });
    final watch = Stopwatch()..start();
    final all = await repository.watchSummaries().first;
    final found = const LibraryFilter(query: 'tomaat 77').apply(all, 'nl');
    watch.stop();
    expect(all, hasLength(1000));
    // Number 77 and 770 to 779.
    expect(found, hasLength(11));
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });
}
