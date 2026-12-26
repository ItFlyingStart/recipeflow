import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/data/backup_format.dart';
import 'package:recipeflow/data/recipe_repository.dart';
import 'package:recipeflow/data/settings_repository.dart';
import 'package:recipeflow/data/shopping_repository.dart';
import 'package:recipeflow/domain/app_settings.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/shopping.dart';
import 'package:recipeflow/features/backup/restore_page.dart';
import 'package:recipeflow/features/cooking/cooking_screen.dart';
import 'package:recipeflow/features/cooking/timer_alarm.dart';
import 'package:recipeflow/features/editor/editor_screen.dart';
import 'package:recipeflow/features/editor/part_pages.dart';
import 'package:recipeflow/features/import/ask_ai_sheet.dart';
import 'package:recipeflow/features/recipe/recipe_screen.dart';
import 'package:recipeflow/features/shopping/add_ingredients_page.dart';
import 'package:recipeflow/services/backup_service.dart';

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
      for (final filled in [false, true]) {
        testWidgets(
          '${filled ? 'filled' : 'empty'}, $name, $language, ${theme.name}, text x$scale',
          (tester) async {
            final semantics = tester.ensureSemantics();
            tester.view
              ..physicalSize = size
              ..devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            final db = memoryDatabase();
            await SettingsRepository(db).setLanguage(language);
            await SettingsRepository(db).setTheme(theme);
            if (filled) {
              await RecipeRepository(db).save(
                fullRecipe(
                  title: 'Tomato soup with a rather long name, for a test',
                ),
              );
              await RecipeRepository(db).saveDraft(
                Recipe(
                  originalLocale: 'nl',
                  title: LocalText(nl: 'Halve taart'),
                ),
                isNew: true,
              );
            }
            if (filled) {
              final recipe = fullRecipe();
              await ShoppingRepository(db).addAll([
                for (final i in itemsFor(recipe, recipe.ingredients, language))
                  ShoppingItem(
                    name: i.name,
                    quantity: i.quantity,
                    unit: i.unit,
                    freeText: i.freeText,
                    aisle: i.aisle,
                    checked: i.quantity == null,
                  ),
              ]);
            }
            await pumpApp(tester, db);
            Future<void> check(String screen) async {
              // Text that does not fit throws by itself.
              for (final guideline in [
                labeledTapTargetGuideline,
                androidTapTargetGuideline,
                if (scale == 1) textContrastGuideline,
              ]) {
                await expectLater(
                  tester,
                  meetsGuideline(guideline),
                  reason: screen,
                );
              }
            }

            /// Checks the screen from top to bottom.
            Future<void> checkAll(String screen) async {
              await check(screen);
              final list = find
                  .byWidgetPredicate(
                    (w) =>
                        w is Scrollable &&
                        w.axisDirection == AxisDirection.down,
                  )
                  .hitTestable();
              for (var i = 0; i < 30 && list.evaluate().isNotEmpty; i++) {
                final position = tester
                    .state<ScrollableState>(list.first)
                    .position;
                if (position.extentAfter < 1) break;
                position.jumpTo(
                  (position.pixels + position.viewportDimension * 0.7).clamp(
                    0,
                    position.maxScrollExtent,
                  ),
                );
                await tester.pumpAndSettle();
                // A button half scrolled out of view measures too small, so
                // measure those again a bit further.
                for (final target in [
                  labeledTapTargetGuideline,
                  androidTapTargetGuideline,
                ]) {
                  if ((await target.evaluate(tester)).passed) continue;
                  position.jumpTo(
                    position.pixels - 60 < 0
                        ? position.maxScrollExtent
                        : position.pixels - 60,
                  );
                  await tester.pumpAndSettle();
                }
                await check('$screen at ${position.pixels}');
              }
            }

            final navigation = find.byWidgetPredicate(
              (w) => w is NavigationBar || w is NavigationRail,
            );
            Future<void> openTab(IconData icon) async {
              final target = find.descendant(
                of: navigation,
                matching: find.byIcon(icon),
              );
              await tester.ensureVisible(target);
              await tester.pumpAndSettle();
              await tester.tap(target);
              await tester.pumpAndSettle();
            }

            final tabs = [
              Icons.menu_book_outlined,
              Icons.shopping_basket_outlined,
              Icons.settings_outlined,
              Icons.home_outlined,
            ];
            if (!filled) {
              await checkAll('empty home');
              for (final icon in tabs) {
                await openTab(icon);
                await checkAll('empty $icon');
              }
              semantics.dispose();
              return;
            }
            await checkAll('home');
            await openTab(Icons.shopping_basket_outlined);
            await checkAll('shopping list');
            await openTab(Icons.menu_book_outlined);
            await checkAll('library');

            final router = GoRouter.of(tester.element(navigation));
            final id = (await db.select(db.recipes).getSingle()).id;
            unawaited(router.push('/recipe/$id'));
            await tester.pumpAndSettle();
            await checkAll('recipe');
            await tapOn(tester, find.byType(FilledButton));
            await checkAll('preparation');
            await tapOn(tester, find.byType(FilledButton));
            await checkAll('step');
            final startTimer = find.textContaining('Start timer ·');
            await tapOn(tester, startTimer);
            await tapOn(tester, startTimer);
            await tapOn(tester, find.byIcon(Icons.pause));
            await checkAll('step with timers');
            await tester.pump(const Duration(minutes: 11));
            await tester.pumpAndSettle();
            expect(find.byType(FilledButton), findsWidgets);
            await check('ringing');
            await tester.tap(
              find.descendant(
                of: find.byType(TimerAlarm),
                matching: find.text('OK'),
              ),
            );
            await tester.pumpAndSettle();
            await checkAll('finished timer');
            await tester.tap(find.byType(FilledButton).hitTestable().last);
            await tester.pumpAndSettle();
            await tester.tap(find.byType(FilledButton).hitTestable().last);
            await tester.pumpAndSettle();
            await checkAll('finish page');
            Navigator.of(tester.element(find.byType(FinishPage))).pop();
            await tester.pumpAndSettle();
            router.pop();
            await tester.pumpAndSettle();
            final navigator = Navigator.of(
              tester.element(find.byType(RecipeScreen)),
            );
            for (final page in [
              AddIngredientsPage(recipe: fullRecipe()),
              RestorePage(
                backup: PreparedBackup(
                  contents: BackupContents(
                    createdAt: DateTime(2026),
                    recipes: [fullRecipe()],
                    drafts: [],
                    sessions: [],
                    shopping: [],
                    settings: const AppSettings(),
                  ),
                  conflicts: 2,
                ),
              ),
            ]) {
              unawaited(
                navigator.push(MaterialPageRoute<void>(builder: (_) => page)),
              );
              await tester.pumpAndSettle();
              await checkAll('${page.runtimeType}');
              navigator.pop();
              await tester.pumpAndSettle();
            }
            unawaited(
              router.push(
                '/import',
                extra: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
              ),
            );
            await tester.pumpAndSettle();
            await checkAll('import');
            final ask = find.byIcon(Icons.forum_outlined).first;
            await tapOn(tester, ask);
            await checkAll('ask an AI');
            Navigator.of(tester.element(find.byType(AskAiSheet))).pop();
            await tester.pumpAndSettle();
            await tapOn(tester, find.byType(FilledButton).last);
            await checkAll('review');
            unawaited(router.push('/edit/$id'));
            await tester.pumpAndSettle();
            await checkAll('editor');
            final recipe = fullRecipe();
            for (final page in [
              IngredientPage(
                ingredient: recipe.ingredients.first,
                language: language,
              ),
              PrepPage(language: language),
              StepPage(
                step: recipe.steps.first,
                recipe: recipe,
                language: language,
              ),
            ]) {
              final context = tester.element(find.byType(EditorScreen));
              unawaited(openPart<Object>(context, page));
              await tester.pumpAndSettle();
              await checkAll('${page.runtimeType}');
              Navigator.of(tester.element(find.byWidget(page))).pop();
              await tester.pumpAndSettle();
            }
            semantics.dispose();
          },
        );
      }
    }
  }
}
