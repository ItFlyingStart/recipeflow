import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/library.dart';
import '../domain/recipe.dart';
import '../domain/recipe_types.dart';
import 'database.dart';

/// Unsaved work in the editor.
class EditorDraft {
  const EditorDraft({required this.recipe, required this.isNew});

  final Recipe recipe;
  final bool isNew;
}

class RecipeRepository {
  RecipeRepository(this._db);

  final AppDatabase _db;

  Stream<List<RecipeSummary>> watchSummaries() => _db
      .customSelect(
        '''
        SELECT r.*,
          (SELECT MAX(completed_at) FROM sessions
             WHERE recipe_id = r.id AND status = 'completed') AS last_cooked,
          (SELECT relative_path FROM media
             WHERE recipe_id = r.id AND is_cover LIMIT 1) AS cover,
          (SELECT GROUP_CONCAT(
               COALESCE(name_en, '') || ' ' || COALESCE(name_nl, ''), ' ')
             FROM ingredients WHERE recipe_id = r.id) AS ingredient_names
        FROM recipes r''',
        readsFrom: {_db.recipes, _db.sessions, _db.media, _db.ingredients},
      )
      .watch()
      .map((rows) => rows.map(_summary).toList());

  RecipeSummary _summary(QueryRow row) {
    final r = _db.recipes.map(row.data);
    return RecipeSummary(
      id: r.id,
      originalLocale: r.originalLocale,
      title: LocalText(en: r.titleEn, nl: r.titleNl),
      status: r.status,
      createdAt: r.createdAt,
      category: r.category,
      cuisine: r.cuisine,
      minutes: r.prepMinutes == null && r.cookMinutes == null
          ? null
          : (r.prepMinutes ?? 0) + (r.cookMinutes ?? 0),
      difficulty: r.difficulty,
      favourite: r.favourite,
      lastCooked: row.readNullable<DateTime>('last_cooked'),
      cover: row.readNullable<String>('cover'),
      searchText: [
        r.titleEn,
        r.titleNl,
        r.descriptionEn,
        r.descriptionNl,
        r.cuisine,
        row.readNullable<String>('ingredient_names'),
      ].nonNulls.join(' '),
    );
  }

  /// Emits null once the recipe is gone.
  Stream<Recipe?> watch(String id) => _db
      .changesOf({
        _db.recipes,
        _db.ingredients,
        _db.prepItems,
        _db.steps,
        _db.stepIngredients,
        _db.media,
      })
      .asyncMap((_) => load(id));

  Future<Recipe?> load(String id) => _db.transaction(() async {
    final r = await (_db.select(
      _db.recipes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (r == null) return null;
    final ingredients =
        await (_db.select(_db.ingredients)
              ..where((t) => t.recipeId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final prepItems =
        await (_db.select(_db.prepItems)
              ..where((t) => t.recipeId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final steps =
        await (_db.select(_db.steps)
              ..where((t) => t.recipeId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final links = await (_db.select(
      _db.stepIngredients,
    )..where((t) => t.stepId.isIn(steps.map((s) => s.id)))).get();
    final media =
        await (_db.select(_db.media)
              ..where((t) => t.recipeId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    return Recipe(
      id: r.id,
      originalLocale: r.originalLocale,
      title: LocalText(en: r.titleEn, nl: r.titleNl),
      description: LocalText(en: r.descriptionEn, nl: r.descriptionNl),
      category: r.category,
      cuisine: r.cuisine,
      servings: r.servings,
      prepMinutes: r.prepMinutes,
      cookMinutes: r.cookMinutes,
      difficulty: r.difficulty,
      sourceUrl: r.sourceUrl,
      creator: r.creator,
      importMethod: r.importMethod,
      reviewedAt: r.reviewedAt,
      favourite: r.favourite,
      revision: r.revision,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      ingredients: [
        for (final i in ingredients)
          Ingredient(
            id: i.id,
            name: LocalText(en: i.nameEn, nl: i.nameNl),
            quantity: i.quantity,
            unit: i.unit,
            freeText: LocalText(en: i.freeTextEn, nl: i.freeTextNl),
            optional: i.optional,
            notes: i.notes,
            aisle: i.aisle,
          ),
      ],
      prepItems: [
        for (final p in prepItems)
          PrepItem(
            id: p.id,
            text: LocalText(en: p.textEn, nl: p.textNl),
          ),
      ],
      steps: [
        for (final s in steps)
          RecipeStep(
            id: s.id,
            title: LocalText(en: s.titleEn, nl: s.titleNl),
            instruction: LocalText(en: s.instructionEn, nl: s.instructionNl),
            // In the order of the ingredient list.
            ingredientIds: [
              for (final i in ingredients)
                if (links.any(
                  (l) => l.stepId == s.id && l.ingredientId == i.id,
                ))
                  i.id,
            ],
            timerSeconds: s.timerSeconds,
          ),
      ],
      media: [
        for (final m in media)
          RecipeMedia(
            id: m.id,
            kind: m.kind,
            stepId: m.stepId,
            file: m.relativePath,
            url: m.url,
            isCover: m.isCover,
          ),
      ],
    );
  });

  /// Stores [recipe] as a new or changed recipe and drops its editor draft.
  Future<void> save(Recipe recipe) => _db.transaction(() async {
    final now = clock.now();
    final old = await (_db.select(
      _db.recipes,
    )..where((t) => t.id.equals(recipe.id))).getSingleOrNull();
    recipe
      ..revision = (old?.revision ?? 0) + 1
      ..createdAt = old?.createdAt ?? now
      ..updatedAt = now
      ..reviewedAt ??= recipe.importMethod == null ? null : now
      // May have changed on the details screen in the meantime.
      ..favourite = old?.favourite ?? recipe.favourite;
    await write(recipe);
    await deleteDraft(recipe.id);
  });

  /// Stores [recipe] exactly as it is, replacing its earlier contents.
  Future<void> write(Recipe recipe) => _db.transaction(() async {
    final id = recipe.id;
    // An update and not a replacement, which would delete the cooking history.
    await _db
        .into(_db.recipes)
        .insertOnConflictUpdate(
          RecipesCompanion.insert(
            id: id,
            originalLocale: recipe.originalLocale,
            titleEn: Value(recipe.title.en),
            titleNl: Value(recipe.title.nl),
            descriptionEn: Value(recipe.description.en),
            descriptionNl: Value(recipe.description.nl),
            category: Value(recipe.category),
            cuisine: Value(recipe.cuisine),
            servings: Value(recipe.servings),
            prepMinutes: Value(recipe.prepMinutes),
            cookMinutes: Value(recipe.cookMinutes),
            difficulty: Value(recipe.difficulty),
            sourceUrl: Value(recipe.sourceUrl),
            creator: Value(recipe.creator),
            importMethod: Value(recipe.importMethod),
            reviewedAt: Value(recipe.reviewedAt),
            favourite: Value(recipe.favourite),
            status: recipe.status,
            revision: Value(recipe.revision),
            createdAt: recipe.createdAt,
            updatedAt: recipe.updatedAt,
          ),
        );
    await (_db.delete(_db.media)..where((t) => t.recipeId.equals(id))).go();
    await (_db.delete(_db.steps)..where((t) => t.recipeId.equals(id))).go();
    await (_db.delete(_db.prepItems)..where((t) => t.recipeId.equals(id))).go();
    await (_db.delete(
      _db.ingredients,
    )..where((t) => t.recipeId.equals(id))).go();
    await _db.batch((batch) {
      for (final (n, i) in recipe.ingredients.indexed) {
        batch.insert(
          _db.ingredients,
          IngredientsCompanion.insert(
            id: i.id,
            recipeId: id,
            position: n,
            nameEn: Value(i.name.en),
            nameNl: Value(i.name.nl),
            quantity: Value(i.quantity),
            unit: Value(i.unit),
            freeTextEn: Value(i.freeText.en),
            freeTextNl: Value(i.freeText.nl),
            optional: Value(i.optional),
            notes: Value(i.notes),
            aisle: Value(i.aisle),
          ),
        );
      }
      for (final (n, p) in recipe.prepItems.indexed) {
        batch.insert(
          _db.prepItems,
          PrepItemsCompanion.insert(
            id: p.id,
            recipeId: id,
            position: n,
            textEn: Value(p.text.en),
            textNl: Value(p.text.nl),
          ),
        );
      }
      for (final (n, s) in recipe.steps.indexed) {
        batch.insert(
          _db.steps,
          StepsCompanion.insert(
            id: s.id,
            recipeId: id,
            position: n,
            titleEn: Value(s.title.en),
            titleNl: Value(s.title.nl),
            instructionEn: Value(s.instruction.en),
            instructionNl: Value(s.instruction.nl),
            timerSeconds: Value(s.timerSeconds),
          ),
        );
        for (final ingredientId in s.ingredientIds.toSet()) {
          batch.insert(
            _db.stepIngredients,
            StepIngredientsCompanion.insert(
              stepId: s.id,
              ingredientId: ingredientId,
            ),
          );
        }
      }
      for (final (n, m) in recipe.media.indexed) {
        batch.insert(
          _db.media,
          MediaCompanion.insert(
            id: m.id,
            recipeId: id,
            stepId: Value(m.stepId),
            kind: m.kind,
            relativePath: Value(m.file),
            url: Value(m.url),
            isCover: Value(m.isCover),
            position: n,
          ),
        );
      }
    });
  });

  Future<void> setFavourite(String id, bool value) =>
      (_db.update(_db.recipes)..where((t) => t.id.equals(id))).write(
        RecipesCompanion(favourite: Value(value)),
      );

  /// Also deletes the cooking history of the recipe.
  Future<void> delete(String id) =>
      (_db.delete(_db.recipes)..where((t) => t.id.equals(id))).go();

  Stream<List<EditorDraft>> watchDrafts() =>
      (_db.select(_db.recipeDrafts)
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch()
          .map((rows) => rows.map(_draft).toList());

  Future<EditorDraft?> loadDraft(String recipeId) async {
    final row = await (_db.select(
      _db.recipeDrafts,
    )..where((t) => t.id.equals(recipeId))).getSingleOrNull();
    return row == null ? null : _draft(row);
  }

  Future<void> saveDraft(Recipe recipe, {required bool isNew}) => _db
      .into(_db.recipeDrafts)
      .insertOnConflictUpdate(
        RecipeDraftsCompanion.insert(
          id: recipe.id,
          recipeId: Value(isNew ? null : recipe.id),
          content: jsonEncode(recipe.toJson()),
          updatedAt: clock.now(),
        ),
      );

  /// Names of all photos and videos in recipes, unsaved edits and the recipe
  /// being cooked.
  Future<Set<String>> usedFiles() => _db.transaction(() async {
    final media = await _db.select(_db.media).get();
    final drafts = await _db.select(_db.recipeDrafts).get();
    final sessions = await (_db.select(
      _db.sessions,
    )..where((t) => t.status.equalsValue(SessionStatus.active))).get();
    return {
      for (final m in media) ?m.relativePath,
      for (final json in [
        for (final d in drafts) d.content,
        for (final s in sessions) s.snapshot,
      ])
        for (final m in Recipe.fromJson(
          jsonDecode(json) as Map<String, Object?>,
        ).media)
          ?m.file,
    };
  });

  Future<void> deleteDraft(String recipeId) =>
      (_db.delete(_db.recipeDrafts)..where((t) => t.id.equals(recipeId))).go();

  static EditorDraft _draft(RecipeDraft row) => EditorDraft(
    recipe: Recipe.fromJson(jsonDecode(row.content) as Map<String, Object?>),
    isNew: row.recipeId == null,
  );
}
