import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/app/providers.dart';
import 'package:recipeflow/data/recipe_repository.dart';

import '../support.dart';

void main() {
  testWidgets('from recipe to shared list', (tester) async {
    final db = memoryDatabase();
    await RecipeRepository(db).save(fullRecipe());
    String? shared;
    await pumpApp(
      tester,
      db,
      overrides: [
        shareTextProvider.overrideWithValue((text) async => shared = text),
      ],
    );
    await tapOn(tester, find.text('Tomato soup'));
    for (var i = 0; i < 2; i++) {
      await tapOn(tester, find.text('Add to shopping list'));
      await tapOn(tester, find.text('Add 1 item'));
    }
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shopping'));
    await tester.pumpAndSettle();
    expect(find.text('800 g'), findsOneWidget);
    // The message that covers the button goes away.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Item'), 'Milk');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '1 bottle',
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Dairy and eggs'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions for Tomatoes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '900');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();
    expect(
      shared,
      'Shopping list\n\nFruit and vegetables\n- 900 g Tomatoes\n\n'
      'Dairy and eggs\n- 1 bottle Milk',
    );

    await tapOn(tester, find.text('Milk'));
    expect(find.text('In the basket'), findsOneWidget);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove ticked items'));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsNothing);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear the list'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear the list'));
    await tester.pumpAndSettle();
    expect(find.text('Tomatoes'), findsNothing);
  });
}
