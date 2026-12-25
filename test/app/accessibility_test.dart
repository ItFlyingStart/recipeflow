import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/data/settings_repository.dart';
import 'package:recipeflow/domain/app_settings.dart';

import '../support.dart';

const _sizes = {
  'phone': Size(411, 890),
  'small phone': Size(320, 568),
  'landscape': Size(890, 411),
  'tablet': Size(1280, 800),
};

void main() {
  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final (language, theme, scale) in [
      ('en', ThemeChoice.light, 1.0),
      ('nl', ThemeChoice.dark, 1.0),
      ('nl', ThemeChoice.light, 2.0),
    ]) {
      testWidgets('$name, $language, ${theme.name}, text x$scale', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final db = memoryDatabase();
        await SettingsRepository(db).setLanguage(language);
        await SettingsRepository(db).setTheme(theme);
        await pumpApp(tester, db);
        final navigation = find.byWidgetPredicate(
          (w) => w is NavigationBar || w is NavigationRail,
        );
        for (final icon in [
          Icons.home,
          Icons.menu_book_outlined,
          Icons.shopping_basket_outlined,
          Icons.settings_outlined,
        ]) {
          final target = find.descendant(
            of: navigation,
            matching: find.byIcon(icon),
          );
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
          // Text that does not fit throws by itself.
          for (final guideline in [
            labeledTapTargetGuideline,
            androidTapTargetGuideline,
            if (scale == 1) textContrastGuideline,
          ]) {
            await expectLater(
              tester,
              meetsGuideline(guideline),
              reason: '$icon',
            );
          }
        }
        semantics.dispose();
      });
    }
  }
}
