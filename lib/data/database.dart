import 'package:drift/drift.dart';

import '../domain/recipe_types.dart';
import 'database.steps.dart';

part 'database.g.dart';

@DataClassName('RecipeRow')
class Recipes extends Table {
  TextColumn get id => text()();
  TextColumn get originalLocale => text()();
  TextColumn get titleEn => text().nullable()();
  TextColumn get titleNl => text().nullable()();
  TextColumn get descriptionEn => text().nullable()();
  TextColumn get descriptionNl => text().nullable()();
  TextColumn get category => textEnum<Category>().nullable()();
  TextColumn get cuisine => text().nullable()();
  RealColumn get servings => real().nullable()();
  IntColumn get prepMinutes => integer().nullable()();
  IntColumn get cookMinutes => integer().nullable()();
  TextColumn get difficulty => textEnum<Difficulty>().nullable()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get creator => text().nullable()();
  TextColumn get importMethod => textEnum<ImportMethod>().nullable()();
  DateTimeColumn get reviewedAt => dateTime().nullable()();
  BoolColumn get favourite => boolean().withDefault(const Constant(false))();
  TextColumn get status => textEnum<RecipeStatus>()();

  /// Goes up with every saved change.
  IntColumn get revision => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('IngredientRow')
@TableIndex(name: 'ingredients_recipe', columns: {#recipeId})
class Ingredients extends Table {
  TextColumn get id => text()();
  TextColumn get recipeId =>
      text().references(Recipes, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get nameNl => text().nullable()();
  RealColumn get quantity => real().nullable()();
  TextColumn get unit => textEnum<Unit>().nullable()();

  /// An amount in words, such as "a pinch". Never scaled.
  TextColumn get freeTextEn => text().nullable()();
  TextColumn get freeTextNl => text().nullable()();
  BoolColumn get optional => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  TextColumn get aisle => textEnum<Aisle>().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Things to do before cooking starts.
@DataClassName('PrepItemRow')
@TableIndex(name: 'prep_items_recipe', columns: {#recipeId})
class PrepItems extends Table {
  TextColumn get id => text()();
  TextColumn get recipeId =>
      text().references(Recipes, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get textEn => text().nullable()();
  TextColumn get textNl => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StepRow')
@TableIndex(name: 'steps_recipe', columns: {#recipeId})
class Steps extends Table {
  TextColumn get id => text()();
  TextColumn get recipeId =>
      text().references(Recipes, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get titleEn => text().nullable()();
  TextColumn get titleNl => text().nullable()();
  TextColumn get instructionEn => text().nullable()();
  TextColumn get instructionNl => text().nullable()();
  IntColumn get timerSeconds => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class StepIngredients extends Table {
  TextColumn get stepId =>
      text().references(Steps, #id, onDelete: KeyAction.cascade)();
  TextColumn get ingredientId =>
      text().references(Ingredients, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {stepId, ingredientId};
}

@DataClassName('MediaRow')
@TableIndex(name: 'media_recipe', columns: {#recipeId})
class Media extends Table {
  TextColumn get id => text()();
  TextColumn get recipeId =>
      text().references(Recipes, #id, onDelete: KeyAction.cascade)();

  /// Null when the media belong to the recipe as a whole.
  TextColumn get stepId =>
      text().nullable().references(Steps, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<MediaKind>()();

  /// File name inside the app's own media folder.
  TextColumn get relativePath => text().nullable()();
  TextColumn get url => text().nullable()();
  TextColumn get mimeType => text().nullable()();
  BoolColumn get isCover => boolean().withDefault(const Constant(false))();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Unsaved work in the editor. The recipe itself changes only on Save.
class RecipeDrafts extends Table {
  TextColumn get id => text()();

  /// Null for a new recipe.
  TextColumn get recipeId =>
      text().nullable().references(Recipes, #id, onDelete: KeyAction.cascade)();

  /// The recipe as JSON.
  TextColumn get content => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SessionRow')
@TableIndex(name: 'sessions_recipe', columns: {#recipeId})
class Sessions extends Table {
  TextColumn get id => text()();
  TextColumn get recipeId =>
      text().references(Recipes, #id, onDelete: KeyAction.cascade)();
  IntColumn get recipeRevision => integer()();

  /// The recipe as JSON when cooking started, so later edits change nothing.
  TextColumn get snapshot => text()();
  RealColumn get servings => real().nullable()();

  /// Null while preparing.
  IntColumn get currentStep => integer().nullable()();
  TextColumn get status => textEnum<SessionStatus>()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get rating => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SessionChecks extends Table {
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get checklistItemId => text()();
  BoolColumn get checked => boolean()();

  @override
  Set<Column> get primaryKey => {sessionId, checklistItemId};
}

@DataClassName('TimerRow')
@TableIndex(name: 'timers_session', columns: {#sessionId})
class Timers extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get label => text()();
  IntColumn get totalSeconds => integer()();

  /// Set while running and after finishing, in milliseconds since 1970: a date
  /// column keeps whole seconds only.
  IntColumn get endAt => integer().nullable()();

  /// Set while paused.
  IntColumn get remainingSeconds => integer().nullable()();
  TextColumn get status => textEnum<TimerStatus>()();
  IntColumn get notificationId => integer().unique()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ShoppingListRow')
class ShoppingLists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ShoppingItemRow')
@TableIndex(name: 'shopping_items_list', columns: {#listId})
class ShoppingItems extends Table {
  TextColumn get id => text()();
  TextColumn get listId =>
      text().references(ShoppingLists, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  RealColumn get quantity => real().nullable()();
  TextColumn get unit => textEnum<Unit>().nullable()();

  /// An amount in words, such as "a pinch".
  TextColumn get freeText => text().nullable()();
  TextColumn get aisle => textEnum<Aisle>()();
  BoolColumn get checked => boolean().withDefault(const Constant(false))();

  /// Changed by hand, so adding recipes leaves it alone.
  BoolColumn get edited => boolean().withDefault(const Constant(false))();
  TextColumn get recipeId =>
      text().nullable().references(Recipes, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Recipes,
    Ingredients,
    PrepItems,
    Steps,
    StepIngredients,
    Media,
    RecipeDrafts,
    Sessions,
    SessionChecks,
    Timers,
    ShoppingLists,
    ShoppingItems,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// After changing a table, raise this, run `dart run drift_dev
  /// make-migrations` and add the upgrade step.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      // Where an imported recipe comes from.
      from1To2: (m, schema) async {
        await m.addColumn(schema.recipes, schema.recipes.creator);
        await m.addColumn(schema.recipes, schema.recipes.importMethod);
        await m.addColumn(schema.recipes, schema.recipes.reviewedAt);
      },
    ),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Emits at once, and again whenever one of [tables] changes.
  Stream<void> changesOf(Set<TableInfo<Table, Object?>> tables) {
    // Drift shares the stream of queries with the same text, whatever tables
    // they read, so the text has to name them.
    final names = [for (final t in tables) t.actualTableName]..sort();
    return customSelect(
      'SELECT 1 /* ${names.join(', ')} */',
      readsFrom: tables,
    ).watch();
  }
}
