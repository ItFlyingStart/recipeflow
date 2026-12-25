import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/domain/recipe_types.dart';

import '../support.dart';

void main() {
  final now = DateTime(2026, 5);

  Future<void> addRecipe(AppDatabase db) => db.batch((batch) {
    batch
      ..insert(
        db.recipes,
        RecipesCompanion.insert(
          id: 'r',
          originalLocale: 'en',
          status: RecipeStatus.ready,
          createdAt: now,
          updatedAt: now,
        ),
      )
      ..insert(
        db.ingredients,
        IngredientsCompanion.insert(id: 'i', recipeId: 'r', position: 0),
      )
      ..insert(
        db.steps,
        StepsCompanion.insert(id: 's', recipeId: 'r', position: 0),
      )
      ..insert(
        db.stepIngredients,
        StepIngredientsCompanion.insert(stepId: 's', ingredientId: 'i'),
      )
      ..insert(
        db.sessions,
        SessionsCompanion.insert(
          id: 'c',
          recipeId: 'r',
          recipeRevision: 1,
          snapshot: '{}',
          status: SessionStatus.active,
          startedAt: now,
        ),
      )
      ..insert(
        db.shoppingLists,
        ShoppingListsCompanion.insert(id: 'l', name: 'List', createdAt: now),
      )
      ..insert(
        db.shoppingItems,
        ShoppingItemsCompanion.insert(
          id: 'x',
          listId: 'l',
          position: 0,
          name: 'Pasta',
          aisle: Aisle.pantry,
          recipeId: const Value('r'),
        ),
      );
  });

  test('deleting a recipe deletes its parts but not the shopping', () async {
    final db = memoryDatabase();
    await addRecipe(db);
    await db.delete(db.recipes).go();
    for (final table in <TableInfo<Table, Object?>>[
      db.ingredients,
      db.steps,
      db.stepIngredients,
      db.sessions,
    ]) {
      expect(await db.select(table).get(), isEmpty);
    }
    expect((await db.select(db.shoppingItems).getSingle()).recipeId, isNull);
  });

  test('parts of an unknown recipe are refused', () async {
    final db = memoryDatabase();
    await expectLater(
      db
          .into(db.ingredients)
          .insert(
            IngredientsCompanion.insert(id: 'i', recipeId: '?', position: 0),
          ),
      throwsException,
    );
  });
}
