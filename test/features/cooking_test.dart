import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/data/recipe_repository.dart';
import 'package:recipeflow/domain/recipe_types.dart';

import '../support.dart';

void main() {
  late AppDatabase db;
  late FakeNotifications notifications;
  late FakeBell bell;
  late FakeScreenLock screen;

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    db,
    notifications: notifications,
    bell: bell,
    screenLock: screen,
  );

  Future<void> tap(WidgetTester tester, String text) =>
      tapOn(tester, find.text(text));

  setUp(() async {
    db = memoryDatabase();
    notifications = FakeNotifications();
    bell = FakeBell();
    screen = FakeScreenLock();
  });

  testWidgets('cooks from start to finish, across a restart', (tester) async {
    await RecipeRepository(db).save(fullRecipe());
    await open(tester);
    await tap(tester, 'Tomato soup');
    await tester.tap(find.byTooltip('More portions'));
    await tester.pumpAndSettle();
    await tap(tester, 'Start cooking');
    expect(screen.on, isTrue);
    expect(find.text('0 of 3 ready'), findsOneWidget);
    await tap(tester, 'Take out a pan');
    expect(find.text('1 of 3 ready'), findsOneWidget);
    await tap(tester, 'Start with step 1');
    expect(find.text('600 g'), findsOneWidget);
    await tap(tester, 'Start timer · 10:00');
    expect(notifications.permissionRequests, 1);
    await tester.pump(const Duration(minutes: 4));
    expect(find.text('6:00'), findsOneWidget);

    // As if Android closed the app for a minute.
    await tester.pumpWidget(const SizedBox());
    expect(screen.on, isFalse);
    await tester.pump(const Duration(minutes: 1));
    await open(tester);
    expect(find.text('Tomato soup · Step 1 of 2'), findsOneWidget);
    await tap(tester, 'Continue cooking');
    expect(find.textContaining(RegExp(r'^4:5\d$')), findsOneWidget);
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(find.text('Simmer: time is up'), findsOneWidget);
    expect(bell.ringing, isTrue);
    await tap(tester, 'OK');
    expect(bell.ringing, isFalse);

    await tap(tester, 'Next step');
    await tap(tester, 'Previous');
    await tap(tester, 'Next step');
    await tap(tester, 'Finish');
    await tester.tap(find.byTooltip('4 stars'));
    await tester.enterText(find.byType(TextField), 'More salt');
    await tap(tester, 'Save and close');
    expect(find.text('Continue cooking'), findsNothing);
    await tap(tester, 'Tomato soup');
    await tester.scrollUntilVisible(find.text('More salt'), 300);
    expect(find.text('★★★★☆'), findsOneWidget);
    final session = await db.select(db.sessions).getSingle();
    expect(session.status, SessionStatus.completed);
    expect(screen.on, isFalse);
  });

  testWidgets('works without permission for notifications', (tester) async {
    notifications.allowed = false;
    await RecipeRepository(db).save(fullRecipe());
    await open(tester);
    await tap(tester, 'Tomato soup');
    await tap(tester, 'Start cooking');
    await tap(tester, 'Start with step 1');
    await tap(tester, 'Start timer · 10:00');
    expect(find.textContaining('only ring while'), findsOneWidget);
    await tester.pump(const Duration(minutes: 10));
    await tester.pumpAndSettle();
    expect(bell.ringing, isTrue);
  });

  testWidgets('explains late timers once', (tester) async {
    notifications.exact = false;
    await RecipeRepository(db).save(fullRecipe());
    await open(tester);
    await tap(tester, 'Tomato soup');
    await tap(tester, 'Start cooking');
    await tap(tester, 'Start with step 1');
    await tap(tester, 'Start timer · 10:00');
    await tap(tester, 'Not now');
    await tap(tester, 'Start timer · 10:00');
    expect(find.text('Not now'), findsNothing);
    expect(notifications.planned, hasLength(2));
  });

  testWidgets('asks before stopping another recipe', (tester) async {
    await RecipeRepository(db).save(fullRecipe());
    await RecipeRepository(db).save(fullRecipe(title: 'Bread'));
    await open(tester);
    await tap(tester, 'Tomato soup');
    await tap(tester, 'Start cooking');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Resume cooking'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tap(tester, 'Bread');
    await tap(tester, 'Start cooking');
    expect(find.textContaining('still cooking Tomato soup'), findsOneWidget);
    await tap(tester, 'Stop it and start');
    expect(find.text('0 of 3 ready'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
  });

  testWidgets('a tapped notification opens the cooking screen', (tester) async {
    await RecipeRepository(db).save(fullRecipe());
    await open(tester);
    notifications.open!();
    await tester.pumpAndSettle();
    expect(
      find.text('You are not cooking anything right now.'),
      findsOneWidget,
    );
    await tap(tester, 'Back to home');
    expect(find.text('Tomato soup'), findsOneWidget);
  });
}
