import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/app/app.dart';
import 'package:recipeflow/app/providers.dart';
import 'package:recipeflow/data/database.dart';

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
