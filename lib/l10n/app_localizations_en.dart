// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Recipe Flow';

  @override
  String get navHome => 'Home';

  @override
  String get navRecipes => 'Recipes';

  @override
  String get navShopping => 'Shopping';

  @override
  String get navSettings => 'Settings';

  @override
  String get close => 'Close';

  @override
  String get damagedData =>
      'Your recipes could not be read. The damaged file has been kept and the app started with an empty cookbook.';

  @override
  String get homeEmptyTitle => 'Your cookbook is empty';

  @override
  String get homeEmptyMessage => 'Recipes you save will appear here.';

  @override
  String get libraryTitle => 'My recipes';

  @override
  String get libraryEmptyTitle => 'No recipes yet';

  @override
  String get libraryEmptyMessage => 'Recipes you save will appear here.';

  @override
  String get shoppingTitle => 'Shopping list';

  @override
  String get shoppingEmptyTitle => 'Nothing to buy';

  @override
  String get shoppingEmptyMessage => 'Your shopping list is empty.';

  @override
  String get followDevice => 'Same as device';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get textLarge => 'Large';

  @override
  String get textExtraLarge => 'Extra large';

  @override
  String get settingsLicences => 'Licences';

  @override
  String get settingsFailed => 'The setting could not be saved.';
}
