import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/database.dart';
import '../data/open_database.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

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

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);
