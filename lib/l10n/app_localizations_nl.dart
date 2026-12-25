// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Recipe Flow';

  @override
  String get navHome => 'Home';

  @override
  String get navRecipes => 'Recepten';

  @override
  String get navShopping => 'Boodschappen';

  @override
  String get navSettings => 'Instellingen';

  @override
  String get close => 'Sluiten';

  @override
  String get damagedData =>
      'Je recepten konden niet worden gelezen. Het beschadigde bestand is bewaard en de app is gestart met een leeg kookboek.';

  @override
  String get homeEmptyTitle => 'Je kookboek is leeg';

  @override
  String get homeEmptyMessage => 'Recepten die je bewaart, verschijnen hier.';

  @override
  String get libraryTitle => 'Mijn recepten';

  @override
  String get libraryEmptyTitle => 'Nog geen recepten';

  @override
  String get libraryEmptyMessage =>
      'Recepten die je bewaart, verschijnen hier.';

  @override
  String get shoppingTitle => 'Boodschappenlijst';

  @override
  String get shoppingEmptyTitle => 'Niets te kopen';

  @override
  String get shoppingEmptyMessage => 'Je boodschappenlijst is leeg.';

  @override
  String get followDevice => 'Zelfde als apparaat';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsTheme => 'Thema';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get settingsTextSize => 'Tekstgrootte';

  @override
  String get textLarge => 'Groot';

  @override
  String get textExtraLarge => 'Extra groot';

  @override
  String get settingsLicences => 'Licenties';

  @override
  String get settingsFailed => 'De instelling kon niet worden opgeslagen.';
}
