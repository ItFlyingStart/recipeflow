import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/database.dart';
import '../data/open_database.dart';
import '../data/recipe_repository.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';
import '../domain/library.dart';
import '../domain/recipe.dart';

/// Whether a damaged database was set aside while starting.
class DamagedData extends Notifier<bool> {
  @override
  bool build() => false;

  void report() => state = true;
}

final damagedDataProvider = NotifierProvider<DamagedData, bool>(
  DamagedData.new,
);

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(
    openUserDatabase(
      getApplicationSupportDirectory,
      onDamaged: (_) => ref.read(damagedDataProvider.notifier).report(),
    ),
  );
  ref.onDispose(database.close);
  return database;
});

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => RecipeRepository(ref.watch(databaseProvider)),
);

final summariesProvider = StreamProvider<List<RecipeSummary>>(
  (ref) => ref.watch(recipeRepositoryProvider).watchSummaries(),
);

final draftsProvider = StreamProvider<List<EditorDraft>>(
  (ref) => ref.watch(recipeRepositoryProvider).watchDrafts(),
);

/// Null when the recipe does not exist.
final recipeProvider = StreamProvider.autoDispose.family<Recipe?, String>(
  (ref, id) => ref.watch(recipeRepositoryProvider).watch(id),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);
