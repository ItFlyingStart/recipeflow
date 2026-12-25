import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/data/recipe_repository.dart';

import '../support.dart';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), text);
  await tester.pumpAndSettle();
}

Future<int> _count(AppDatabase db) async =>
    (await db.select(db.recipes).get()).length;

void main() {
  testWidgets('writes a complete recipe', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tapOn(tester, find.text('Add recipe'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Give the recipe a title.'), findsOneWidget);
    await _type(tester, 'Title', 'Fried egg');
    await _type(tester, 'Portions', '2');
    await tapOn(tester, find.text('Nederlands'));
    await _type(tester, 'Title', 'Spiegelei');
    await tapOn(tester, find.text('English'));

    await tapOn(tester, find.text('Add ingredient'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Give the ingredient a name.'), findsOneWidget);
    await _type(tester, 'Name', 'Butter');
    await _type(tester, 'Amount', '1 1/2');
    await tapOn(tester, find.text('Unit'));
    await tester.tap(find.text('tbsp').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tapOn(tester, find.text('Add step'));
    await _type(tester, 'Instruction', 'Fry the egg.');
    await _type(tester, 'Timer in minutes (optional)', '2,5');
    await tapOn(tester, find.widgetWithText(FilterChip, 'Butter'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Fried egg'), findsOneWidget);
    expect(find.text('1½ tbsp'), findsOneWidget);
    await tester.tap(find.byTooltip('More portions'));
    await tester.pumpAndSettle();
    expect(find.text('3 portions'), findsOneWidget);
    expect(find.text('2¼ tbsp'), findsOneWidget);
    final step = await db.select(db.steps).getSingle();
    expect(step.timerSeconds, 150);
    expect((await db.select(db.recipes).getSingle()).titleNl, 'Spiegelei');
    expect(await db.select(db.recipeDrafts).get(), isEmpty);
  });

  testWidgets('an interrupted edit comes back', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tapOn(tester, find.text('Add recipe'));
    await _type(tester, 'Title', 'Half a recipe');
    await tester.pump(const Duration(seconds: 1));

    // As if Android closed the app.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, db);
    expect(await _count(db), 0);
    await tapOn(tester, find.text('Half a recipe'));
    expect(find.text('Your unsaved changes are back.'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(await _count(db), 1);
    // A title alone makes a draft.
    expect(find.textContaining('still a draft'), findsOneWidget);
  });

  testWidgets('leaving asks what to do with changes', (tester) async {
    final db = memoryDatabase();
    final recipe = fullRecipe();
    await RecipeRepository(db).save(recipe);
    await pumpApp(tester, db);
    await tapOn(tester, find.text('Tomato soup'));
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await _type(tester, 'Title', 'Changed');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Changed'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato soup'), findsOneWidget);
    expect(await db.select(db.recipeDrafts).get(), isEmpty);
  });

  testWidgets('duplicates, marks and deletes', (tester) async {
    final db = memoryDatabase();
    await RecipeRepository(db).save(fullRecipe());
    await pumpApp(tester, db);
    await tapOn(tester, find.text('Tomato soup'));
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato soup (copy)'), findsOneWidget);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await _count(db), 2);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect((await db.select(db.recipes).getSingle()).titleEn, 'Tomato soup');
  });

  testWidgets('searches and filters the library', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tapOn(tester, find.text('Add sample recipes'));
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'tomaat');
    await tester.pumpAndSettle();
    expect(find.text('Tomato pasta'), findsOneWidget);
    expect(find.text('Dutch pancakes'), findsNothing);
    await tester.enterText(find.byType(TextField), 'nonsense');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Clear filters'));
    await tester.tap(find.widgetWithText(FilterChip, 'Category'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Dessert'));
    await tester.pumpAndSettle();
    expect(find.text('Apple crumble'), findsOneWidget);
    expect(find.text('Tomato pasta'), findsNothing);
  });
}
