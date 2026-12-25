import '../domain/app_settings.dart';
import 'database.dart';

const _language = 'language';
const _theme = 'theme';
const _textSize = 'textSize';
const _exactExplained = 'exactExplained';

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// Unknown or missing values fall back to the defaults.
  Stream<AppSettings> watch() =>
      _db.select(_db.settings).watch().map(_settings);

  Future<AppSettings> load() async =>
      _settings(await _db.select(_db.settings).get());

  static AppSettings _settings(List<Setting> rows) {
    final values = {for (final row in rows) row.key: row.value};
    final language = values[_language];
    return AppSettings(
      languageCode: AppSettings.languageCodes.contains(language)
          ? language
          : null,
      theme:
          ThemeChoice.values.asNameMap()[values[_theme]] ?? ThemeChoice.system,
      textSize:
          TextSize.values.asNameMap()[values[_textSize]] ?? TextSize.device,
    );
  }

  /// Null follows the device language.
  Future<void> setLanguage(String? languageCode) =>
      _put(_language, languageCode ?? '');

  Future<void> setTheme(ThemeChoice theme) => _put(_theme, theme.name);

  Future<void> setTextSize(TextSize size) => _put(_textSize, size.name);

  /// Whether the user has been told about late timers. Returns false once.
  Future<bool> checkExactExplained() async {
    final row = await (_db.select(
      _db.settings,
    )..where((t) => t.key.equals(_exactExplained))).getSingleOrNull();
    if (row == null) await _put(_exactExplained, 'true');
    return row != null;
  }

  Future<void> _put(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
