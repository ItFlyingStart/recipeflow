import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show AxisDirection, Scrollable;
import 'package:recipeflow/app/app.dart';
import 'package:recipeflow/app/providers.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';

AppDatabase memoryDatabase() {
  final db = AppDatabase(
    // Closing streams at once leaves no timers behind in widget tests.
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  return db;
}

/// Shows the app on a phone, unless the test has chosen another screen.
Future<void> pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  List<Override> overrides = const [],
}) async {
  if (tester.view.devicePixelRatio != 1) {
    tester.view
      ..physicalSize = const Size(411, 890)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), ...overrides],
      child: const RecipeFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// A recipe that uses every field.
Recipe fullRecipe({String title = 'Tomato soup', String? titleNl}) {
  final tomatoes = Ingredient(
    name: LocalText(en: 'Tomatoes', nl: 'Tomaten'),
    quantity: 400,
    unit: Unit.g,
    notes: 'Ripe',
    aisle: Aisle.produce,
  );
  final salt = Ingredient(
    name: LocalText(en: 'Salt', nl: 'Zout'),
    freeText: LocalText(en: 'a pinch', nl: 'een snufje'),
    optional: true,
  );
  final step = RecipeStep(
    title: LocalText(en: 'Simmer'),
    instruction: LocalText(en: 'Simmer the tomatoes.', nl: 'Laat pruttelen.'),
    ingredientIds: [tomatoes.id],
    timerSeconds: 600,
  );
  return Recipe(
    originalLocale: 'en',
    title: LocalText(en: title, nl: titleNl),
    description: LocalText(en: 'Red and warm.'),
    category: Category.soup,
    cuisine: 'Dutch',
    servings: 2,
    prepMinutes: 10,
    cookMinutes: 20,
    difficulty: Difficulty.easy,
    sourceUrl: 'https://example.com/soup',
    createdAt: DateTime(2026, 5),
    updatedAt: DateTime(2026, 5),
    ingredients: [tomatoes, salt],
    prepItems: [PrepItem(text: LocalText(en: 'Take out a pan'))],
    steps: [
      step,
      RecipeStep(instruction: LocalText(en: 'Serve hot.')),
    ],
    media: [
      RecipeMedia(kind: MediaKind.photo, file: 'cover.jpg', isCover: true),
      RecipeMedia(
        kind: MediaKind.link,
        url: 'https://example.com/video',
        stepId: step.id,
      ),
    ],
  );
}

/// Scrolls to [finder] in the topmost list and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}
