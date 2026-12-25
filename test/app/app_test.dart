import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/app/providers.dart';

import '../support.dart';

class _Damaged extends DamagedData {
  @override
  bool build() => true;
}

Future<void> _choose(WidgetTester tester, Finder choice) async {
  await tester.scrollUntilVisible(
    choice,
    100,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(choice);
  await tester.pumpAndSettle();
  await tester.tap(choice);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens every tab, and back returns home', (tester) async {
    await pumpApp(tester, memoryDatabase());
    expect(find.text('Your cookbook is empty'), findsOneWidget);
    for (final (icon, text) in [
      (Icons.menu_book_outlined, 'My recipes'),
      (Icons.shopping_basket_outlined, 'Shopping list'),
      (Icons.settings_outlined, 'Language'),
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(icon),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Your cookbook is empty'), findsOneWidget);
  });

  testWidgets('settings apply at once and are stored', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await _choose(tester, find.text('Nederlands'));
    expect(find.text('Instellingen'), findsWidgets);
    await _choose(tester, find.text('Donker'));
    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.dark);
    await _choose(tester, find.text('Extra groot'));
    expect(MediaQuery.textScalerOf(context).scale(10), 16);

    final stored = await db.select(db.settings).get();
    expect(
      {for (final row in stored) row.key: row.value},
      {'language': 'nl', 'theme': 'dark', 'textSize': 'extraLarge'},
    );
  });

  testWidgets('says so when the data were damaged', (tester) async {
    await pumpApp(
      tester,
      memoryDatabase(),
      overrides: [damagedDataProvider.overrideWith(_Damaged.new)],
    );
    expect(find.textContaining('could not be read'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be read'), findsNothing);
  });
}
