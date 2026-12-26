import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/backup_repository.dart';
import '../data/cooking_repository.dart';
import '../data/database.dart';
import '../data/open_database.dart';
import '../data/recipe_repository.dart';
import '../data/settings_repository.dart';
import '../data/shopping_repository.dart';
import '../domain/app_settings.dart';
import '../domain/cooking.dart';
import '../domain/library.dart';
import '../domain/recipe.dart';
import '../domain/shopping.dart';
import '../services/backup_service.dart';
import '../services/bell.dart';
import '../services/cooking_service.dart';
import '../services/import_device.dart';
import '../services/media_picker.dart';
import '../services/media_store.dart';
import '../services/notifications.dart';
import '../services/screen_lock.dart';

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

final cookingRepositoryProvider = Provider<CookingRepository>(
  (ref) => CookingRepository(ref.watch(databaseProvider)),
);

/// The recipe being cooked, if any.
final sessionProvider = StreamProvider<CookingSession?>(
  (ref) => ref.watch(cookingRepositoryProvider).watchActive(),
);

final timersProvider = StreamProvider<List<CookingTimer>>(
  (ref) => ref.watch(cookingRepositoryProvider).watchTimers(),
);

final historyProvider = StreamProvider.autoDispose
    .family<List<CookedMeal>, String>(
      (ref, id) => ref.watch(cookingRepositoryProvider).watchHistory(id),
    );

final notificationsProvider = Provider<TimerNotifications>(
  (ref) => AndroidTimerNotifications(),
);

final bellProvider = Provider<Bell>((ref) => SoundBell());

final screenLockProvider = Provider<ScreenLock>((ref) => ScreenLock());

final cookingServiceProvider = Provider<CookingService>((ref) {
  final service = CookingService(
    ref.watch(cookingRepositoryProvider),
    ref.watch(notificationsProvider),
    ref.watch(bellProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final shoppingRepositoryProvider = Provider<ShoppingRepository>(
  (ref) => ShoppingRepository(ref.watch(databaseProvider)),
);

final shoppingProvider = StreamProvider<List<ShoppingItem>>(
  (ref) => ref.watch(shoppingRepositoryProvider).watch(),
);

/// Sends a text to another app.
final shareTextProvider = Provider<Future<void> Function(String)>(
  (ref) =>
      (text) => SharePlus.instance.share(ShareParams(text: text)),
);

/// Set in `main`, because finding its folder takes a moment.
final mediaStoreProvider = Provider<MediaStore>(
  (ref) => throw UnimplementedError(),
);

final mediaPickerProvider = Provider<MediaPicker>((ref) => DeviceMediaPicker());

final importDeviceProvider = Provider<ImportDevice>(
  (ref) => AndroidImportDevice(),
);

final aiStatusProvider = FutureProvider.autoDispose<AiStatus>(
  (ref) => ref.watch(importDeviceProvider).aiStatus(),
);

/// The text behind the last import, to compare with while checking it. Kept in
/// memory only: once the app closes, the text of others is gone.
class ImportSource {
  const ImportSource({
    required this.recipeId,
    required this.text,
    this.doubtful = const {},
  });

  final String recipeId;
  final String text;

  /// Ids of steps with numbers that the text does not mention.
  final Set<String> doubtful;
}

class ImportSourceNotifier extends Notifier<ImportSource?> {
  @override
  ImportSource? build() => null;

  void set(ImportSource? source) => state = source;
}

final importSourceProvider =
    NotifierProvider<ImportSourceNotifier, ImportSource?>(
      ImportSourceNotifier.new,
    );

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    BackupRepository(ref.watch(databaseProvider)),
    ref.watch(mediaStoreProvider),
    ref.watch(cookingServiceProvider),
    ref.watch(backupFilesProvider),
  ),
);

final backupFilesProvider = Provider<BackupFiles>((ref) => DeviceBackupFiles());

/// Deletes what an interrupted backup or edit left behind.
final startUpProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    try {
      await ref.read(backupServiceProvider).discard();
    } on Exception {
      // Only costs storage; the next start tries again.
    }
    await ref.read(mediaCleanUpProvider)();
  },
);

/// Deletes photos and videos that nothing uses any more.
final mediaCleanUpProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    try {
      final used = await ref.read(recipeRepositoryProvider).usedFiles();
      await ref.read(mediaStoreProvider).cleanUp(used);
    } on Exception {
      // Only costs storage; the next start tries again.
    }
  },
);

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
