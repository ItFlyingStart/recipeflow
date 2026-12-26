import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/data/recipe_repository.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());

  const versions = GeneratedHelper.versions;
  for (final (i, from) in versions.indexed) {
    for (final to in versions.skip(i + 1)) {
      test('from $from to $to', () async {
        final schema = await verifier.schemaAt(from);
        final db = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(db, to);
        await db.close();
      });
    }
  }

  test('version 1 keeps its recipes, steps and history', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase
      ..execute(
        'INSERT INTO recipes (id, original_locale, title_en, source_url, '
        "status, created_at, updated_at) VALUES ('r', 'en', 'Soup', "
        "'https://example.com', 'ready', 1000, 2000)",
      )
      ..execute(
        'INSERT INTO steps (id, recipe_id, position, instruction_en) '
        "VALUES ('s', 'r', 0, 'Stir.')",
      )
      ..execute(
        'INSERT INTO sessions (id, recipe_id, recipe_revision, status, '
        'snapshot, started_at, completed_at, rating) '
        "VALUES ('h', 'r', 1, 'completed', '{}', 1000, 2000, 5)",
      );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    final recipe = (await RecipeRepository(db).load('r'))!;
    expect(recipe.title.en, 'Soup');
    expect(recipe.sourceUrl, 'https://example.com');
    expect(recipe.steps.single.instruction.en, 'Stir.');
    expect(recipe.importMethod, isNull);
    expect(recipe.needsReview, isFalse);
    expect((await db.select(db.sessions).getSingle()).rating, 5);
  });
}
