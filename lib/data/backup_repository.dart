import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/recipe.dart';
import '../domain/recipe_types.dart';
import 'backup_format.dart';
import 'database.dart';
import 'recipe_repository.dart';
import 'settings_repository.dart';
import 'shopping_repository.dart';

/// What to do with a recipe that differs between the phone and the backup.
enum ConflictChoice { keepMine, useBackup, keepBoth }

/// Reads and replaces the contents of the whole database.
class BackupRepository {
  BackupRepository(this._db)
    : _recipes = RecipeRepository(_db),
      _shopping = ShoppingRepository(_db),
      _settings = SettingsRepository(_db);

  final AppDatabase _db;
  final RecipeRepository _recipes;
  final ShoppingRepository _shopping;
  final SettingsRepository _settings;

  /// In one transaction, so that everything belongs together.
  Future<BackupContents> read() => _db.transaction(() async {
    final ids = await _db.select(_db.recipes).map((r) => r.id).get();
    final checks = await (_db.select(
      _db.sessionChecks,
    )..where((t) => t.checked)).get();
    return BackupContents(
      createdAt: clock.now(),
      recipes: [for (final id in ids) (await _recipes.load(id))!],
      drafts: [
        for (final row in await _db.select(_db.recipeDrafts).get())
          (recipe: _recipe(row.content), isNew: row.recipeId == null),
      ],
      sessions: [
        for (final row in await _db.select(_db.sessions).get())
          SessionRecord(
            id: row.id,
            recipe: _recipe(row.snapshot),
            portions: row.servings,
            step: row.currentStep,
            status: row.status,
            startedAt: row.startedAt,
            completedAt: row.completedAt,
            rating: row.rating,
            notes: row.notes,
            checked: {
              for (final c in checks)
                if (c.sessionId == row.id) c.checklistItemId,
            },
          ),
      ],
      shopping: await _shopping.all(),
      settings: await _settings.load(),
    );
  });

  static Recipe _recipe(String json) =>
      Recipe.fromJson(jsonDecode(json) as Map<String, Object?>);

  /// How many recipes exist both here and in [backup], with other contents.
  Future<int> countConflicts(BackupContents backup) =>
      _db.transaction(() async {
        var count = 0;
        for (final recipe in backup.recipes) {
          final mine = await _recipes.load(recipe.id);
          if (mine != null && !_same(mine, recipe)) count++;
        }
        return count;
      });

  static bool _same(Recipe a, Recipe b) => _contents(a) == _contents(b);

  /// The recipe without what changes by merely saving or marking it.
  static String _contents(Recipe recipe) => jsonEncode(
    recipe.toJson()..removeWhere(
      (key, _) => const {
        'revision',
        'createdAt',
        'updatedAt',
        'favourite',
      }.contains(key),
    ),
  );

  /// Replaces everything. When it fails, nothing has changed.
  Future<void> replace(BackupContents backup) => _db.transaction(() async {
    // Deletes everything that belongs to a recipe as well.
    await _db.delete(_db.recipes).go();
    await _db.delete(_db.recipeDrafts).go();
    await _shopping.deleteAll();
    await backup.recipes.forEachAsync(_recipes.write);
    await backup.sessions.forEachAsync(_writeSession);
    for (final draft in backup.drafts) {
      await _recipes.saveDraft(draft.recipe, isNew: draft.isNew);
    }
    await backup.shopping.forEachAsync(_shopping.save);
    await _settings.setLanguage(backup.settings.languageCode);
    await _settings.setTheme(backup.settings.theme);
    await _settings.setTextSize(backup.settings.textSize);
  });

  /// Adds what is not here yet, and treats recipes that differ as [conflicts]
  /// says. Settings, unsaved edits and the recipe being cooked stay as they
  /// are. When it fails, nothing has changed.
  Future<void> merge(
    BackupContents backup, {
    required ConflictChoice conflicts,
    required String Function(String title) copyTitle,
  }) => _db.transaction(() async {
    for (final recipe in backup.recipes) {
      final mine = await _recipes.load(recipe.id);
      if (mine == null) {
        await _recipes.write(recipe);
      } else if (!_same(mine, recipe)) {
        switch (conflicts) {
          case ConflictChoice.keepMine:
            break;
          case ConflictChoice.useBackup:
            await _recipes.write(recipe..revision = mine.revision + 1);
          case ConflictChoice.keepBoth:
            final copy = recipe.withNewIds();
            for (final language in ['en', 'nl']) {
              if (copy.title[language] case final title?) {
                copy.title[language] = copyTitle(title);
              }
            }
            await _recipes.write(copy);
        }
      }
    }
    final sessions = {...await _db.select(_db.sessions).map((s) => s.id).get()};
    for (final session in backup.sessions) {
      if (session.status == SessionStatus.completed &&
          !sessions.contains(session.id)) {
        await _writeSession(session);
      }
    }
    final items = {for (final i in await _shopping.all()) i.id};
    for (final item in backup.shopping) {
      if (!items.contains(item.id)) await _shopping.save(item);
    }
  });

  Future<void> _writeSession(SessionRecord session) async {
    await _db
        .into(_db.sessions)
        .insert(
          SessionsCompanion.insert(
            id: session.id,
            recipeId: session.recipe.id,
            recipeRevision: session.recipe.revision,
            snapshot: jsonEncode(session.recipe.toJson()),
            servings: Value(session.portions),
            currentStep: Value(session.step),
            status: session.status,
            startedAt: session.startedAt,
            completedAt: Value(session.completedAt),
            rating: Value(session.rating),
            notes: Value(session.notes),
          ),
        );
    for (final id in session.checked) {
      await _db
          .into(_db.sessionChecks)
          .insert(
            SessionChecksCompanion.insert(
              sessionId: session.id,
              checklistItemId: id,
              checked: true,
            ),
          );
    }
  }
}

extension<T> on List<T> {
  Future<void> forEachAsync(Future<void> Function(T) action) async {
    for (final item in this) {
      await action(item);
    }
  }
}
