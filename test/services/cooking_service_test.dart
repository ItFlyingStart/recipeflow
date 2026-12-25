import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/data/cooking_repository.dart';
import 'package:recipeflow/data/recipe_repository.dart';
import 'package:recipeflow/domain/cooking.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';
import 'package:recipeflow/l10n/app_localizations.dart';
import 'package:recipeflow/services/cooking_service.dart';

import '../support.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

void main() {
  late CookingRepository repository;
  late RecipeRepository recipes;
  late FakeNotifications notifications;
  late FakeBell bell;
  late CookingService service;
  late CookingSession session;
  late Recipe recipe;

  /// Runs [body] in a session of a saved recipe, with a clock that only moves
  /// when the test says so.
  void cooking(String name, Future<void> Function(WidgetTester tester) body) {
    testWidgets(name, (tester) async {
      final db = memoryDatabase();
      repository = CookingRepository(db);
      recipes = RecipeRepository(db);
      notifications = FakeNotifications();
      bell = FakeBell();
      recipe = fullRecipe();
      await recipes.save(recipe);
      service = CookingService(repository, notifications, bell);
      await service.startSession(recipe, portions: 4);
      session = (await repository.active())!;
      await tester.pump();
      await body(tester);
      service.dispose();
      await tester.pump(const Duration(minutes: 2));
    });
  }

  Future<CookingTimer> timer() async => (await repository.timers()).single;

  cooking('rings on time while open, without a notification', (tester) async {
    await service.start(session, 'Pasta', const Duration(minutes: 10), _l10n);
    await tester.pump();
    final end = (await timer()).endAt!;
    expect(notifications.planned.values.single.isAfter(end), isTrue);
    await tester.pump(const Duration(minutes: 9, seconds: 59));
    expect(bell.ringing, isFalse);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(bell.ringing, isTrue);
    expect(service.ringing.value.single.label, 'Pasta');
    expect(notifications.planned, isEmpty);
    expect((await timer()).status, TimerStatus.finished);
    service.silence();
    expect(bell.ringing, isFalse);
    expect(service.ringing.value, isEmpty);
  });

  cooking('leaves it to the notification in the background', (tester) async {
    await service.start(session, 'Pasta', const Duration(minutes: 10), _l10n);
    await tester.pump();
    service.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 15));
    expect(bell.ringing, isFalse);
    expect(notifications.planned, hasLength(1));

    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    // It has rung already, so the app only shows it.
    expect(bell.ringing, isFalse);
    expect(service.ringing.value, hasLength(1));
    expect(
      (await timer()).remaining(clock.now()),
      lessThan(const Duration(minutes: -4)),
    );
  });

  cooking('pausing keeps what is left', (tester) async {
    await service.start(session, 'Pasta', const Duration(minutes: 10), _l10n);
    await tester.pump(const Duration(minutes: 4));
    await service.pause(await timer());
    expect(notifications.planned, isEmpty);
    await tester.pump(const Duration(hours: 1));
    expect(bell.ringing, isFalse);
    expect((await timer()).left, const Duration(minutes: 6));
    await service.resume(await timer(), recipe, _l10n);
    await tester.pump(const Duration(minutes: 5));
    expect(bell.ringing, isFalse);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(bell.ringing, isTrue);
  });

  cooking('several timers ring one after the other', (tester) async {
    await service.start(session, 'Pasta', const Duration(minutes: 10), _l10n);
    await service.start(session, 'Sauce', const Duration(minutes: 5), _l10n);
    expect(notifications.planned, hasLength(2));
    await tester.pump(const Duration(minutes: 5));
    await tester.pump();
    expect(service.ringing.value.single.label, 'Sauce');
    service.silence();
    await tester.pump(const Duration(minutes: 5));
    await tester.pump();
    expect(service.ringing.value.single.label, 'Pasta');
  });

  cooking('ending the session or deleting the recipe stops its timers', (
    tester,
  ) async {
    for (final end in [
      () => service.completeSession(session, rating: 4),
      () => service.stopSession(session),
      () => service.startSession(recipe),
      () => service.deleteRecipe(recipe.id, () => recipes.delete(recipe.id)),
    ]) {
      session = (await repository.active()) ?? session;
      if (await repository.active() == null) {
        await service.startSession(recipe);
        session = (await repository.active())!;
      }
      await service.start(session, 'Pasta', const Duration(minutes: 1), _l10n);
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(bell.ringing, isTrue);
      await service.start(session, 'Sauce', const Duration(minutes: 1), _l10n);
      await end();
      expect(bell.ringing, isFalse);
      expect(notifications.planned, isEmpty);
      expect(await repository.timers(), isEmpty);
      await tester.pump();
    }
  });

  cooking('a later edit does not change the session', (tester) async {
    await repository.setStep(session.id, 1);
    await repository.setChecked(session.id, 'x', true);
    await repository.setChecked(session.id, 'y', true);
    await repository.setChecked(session.id, 'y', false);
    await recipes.save(recipe.copy()..steps.removeLast());
    final active = (await repository.active())!;
    expect(active.recipe.steps, hasLength(2));
    expect((active.step, active.portions), (1, 4.0));
    expect(active.checked, {'x'});
  });
}
