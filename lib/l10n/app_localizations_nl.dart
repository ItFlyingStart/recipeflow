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

  @override
  String get cancel => 'Annuleren';

  @override
  String get save => 'Opslaan';

  @override
  String get discard => 'Weggooien';

  @override
  String get delete => 'Verwijderen';

  @override
  String get edit => 'Bewerken';

  @override
  String get add => 'Toevoegen';

  @override
  String get done => 'Klaar';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get loadFailed => 'Dit kon niet worden geladen.';

  @override
  String get actionFailed => 'Dat is niet gelukt. Er is niets gewijzigd.';

  @override
  String get addRecipe => 'Recept toevoegen';

  @override
  String get addSamples => 'Voorbeeldrecepten toevoegen';

  @override
  String get samplesAdded => 'Voorbeeldrecepten toegevoegd.';

  @override
  String get homeRecent => 'Recente recepten';

  @override
  String get homeFavourites => 'Favorieten';

  @override
  String get homeUnfinished => 'Nog niet opgeslagen';

  @override
  String get untitled => 'Recept zonder titel';

  @override
  String get searchHint => 'Zoek recepten of ingrediënten';

  @override
  String get clearSearch => 'Zoekopdracht wissen';

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Filters wissen';

  @override
  String get anyOption => 'Alles';

  @override
  String get noResultsTitle => 'Niets gevonden';

  @override
  String get noResultsMessage =>
      'Geen recept past bij je zoekopdracht en filters.';

  @override
  String get sort => 'Sorteren op';

  @override
  String get sortName => 'Naam';

  @override
  String get sortNewest => 'Laatst toegevoegd';

  @override
  String get sortLastCooked => 'Laatst gekookt';

  @override
  String get filterTime => 'Totale tijd';

  @override
  String upToMinutes(int minutes) {
    return 'Tot $minutes min';
  }

  @override
  String get category => 'Categorie';

  @override
  String get cuisine => 'Keuken';

  @override
  String get difficulty => 'Moeilijkheid';

  @override
  String get difficultyEasy => 'Makkelijk';

  @override
  String get difficultyMedium => 'Gemiddeld';

  @override
  String get difficultyHard => 'Moeilijk';

  @override
  String get categoryBreakfast => 'Ontbijt';

  @override
  String get categoryLunch => 'Lunch';

  @override
  String get categoryDinner => 'Avondeten';

  @override
  String get categorySoup => 'Soep';

  @override
  String get categorySalad => 'Salade';

  @override
  String get categorySide => 'Bijgerecht';

  @override
  String get categoryDessert => 'Nagerecht';

  @override
  String get categoryBaking => 'Bakken';

  @override
  String get categorySnack => 'Tussendoortje';

  @override
  String get categoryDrink => 'Drankje';

  @override
  String get aisleProduce => 'Groente en fruit';

  @override
  String get aisleMeatAndFish => 'Vlees en vis';

  @override
  String get aisleDairyAndEggs => 'Zuivel en eieren';

  @override
  String get aisleBakery => 'Brood';

  @override
  String get aislePantry => 'Voorraadkast';

  @override
  String get aisleSpices => 'Kruiden en specerijen';

  @override
  String get aisleFrozen => 'Diepvries';

  @override
  String get aisleDrinks => 'Dranken';

  @override
  String get aisleOther => 'Overig';

  @override
  String get unitTsp => 'tl';

  @override
  String get unitTbsp => 'el';

  @override
  String unitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'koppen',
      one: 'kop',
    );
    return '$_temp0';
  }

  @override
  String unitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'stuks',
      one: 'stuk',
    );
    return '$_temp0';
  }

  @override
  String unitClove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tenen',
      one: 'teen',
    );
    return '$_temp0';
  }

  @override
  String unitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plakken',
      one: 'plak',
    );
    return '$_temp0';
  }

  @override
  String unitCan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'blikken',
      one: 'blik',
    );
    return '$_temp0';
  }

  @override
  String unitBunch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bossen',
      one: 'bos',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get draft => 'Concept';

  @override
  String get favourite => 'Favoriet';

  @override
  String get addFavourite => 'Aan favorieten toevoegen';

  @override
  String get removeFavourite => 'Uit favorieten verwijderen';

  @override
  String get recipeGone => 'Dit recept bestaat niet meer.';

  @override
  String portions(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount porties',
      one: '1 portie',
    );
    return '$_temp0';
  }

  @override
  String get fewerPortions => 'Minder porties';

  @override
  String get morePortions => 'Meer porties';

  @override
  String prepTime(int minutes) {
    return 'Voorbereiden $minutes min';
  }

  @override
  String cookTime(int minutes) {
    return 'Koken $minutes min';
  }

  @override
  String get optional => 'optioneel';

  @override
  String get ingredients => 'Ingrediënten';

  @override
  String get preparation => 'Voorbereiding';

  @override
  String get steps => 'Stappen';

  @override
  String stepNumber(int number) {
    return 'Stap $number';
  }

  @override
  String source(String site) {
    return 'Bron: $site';
  }

  @override
  String get moreActions => 'Meer acties';

  @override
  String get duplicate => 'Dupliceren';

  @override
  String copyOf(String title) {
    return '$title (kopie)';
  }

  @override
  String get duplicated => 'Recept gedupliceerd.';

  @override
  String get deleteRecipeTitle => 'Dit recept verwijderen?';

  @override
  String get deleteRecipeMessage =>
      'Het recept, de foto\'s en de kookgeschiedenis worden verwijderd. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get deleted => 'Recept verwijderd.';

  @override
  String get draftHint =>
      'Dit recept is nog een concept. Voeg een titel en minstens één stap met uitleg toe om het te koken.';

  @override
  String get newRecipe => 'Nieuw recept';

  @override
  String get editRecipe => 'Recept bewerken';

  @override
  String get textLanguage => 'Taal van de tekst';

  @override
  String get restoredDraft => 'Je niet-opgeslagen wijzigingen zijn terug.';

  @override
  String get basics => 'Algemeen';

  @override
  String get title => 'Titel';

  @override
  String get titleRequired => 'Geef het recept een titel.';

  @override
  String get description => 'Beschrijving';

  @override
  String get servings => 'Porties';

  @override
  String get prepMinutes => 'Voorbereiden (min)';

  @override
  String get cookMinutes => 'Koken (min)';

  @override
  String get sourceUrl => 'Webadres van de bron';

  @override
  String get invalidUrl => 'Vul een adres in dat begint met https://';

  @override
  String get invalidNumber => 'Vul een getal boven nul in.';

  @override
  String get unsavedTitle => 'Wijzigingen opslaan?';

  @override
  String get keepEditing => 'Verder bewerken';

  @override
  String get saveFailed =>
      'Het recept kon niet worden opgeslagen. Je wijzigingen staan er nog.';

  @override
  String get addIngredient => 'Ingrediënt toevoegen';

  @override
  String get editIngredient => 'Ingrediënt bewerken';

  @override
  String get ingredientName => 'Naam';

  @override
  String get amount => 'Hoeveelheid';

  @override
  String get amountHint => '2, 1/2 of een snufje';

  @override
  String get unit => 'Eenheid';

  @override
  String get noUnit => 'Geen';

  @override
  String get optionalIngredient => 'Optioneel ingrediënt';

  @override
  String get notes => 'Notities';

  @override
  String get aisle => 'Afdeling in de winkel';

  @override
  String automaticChoice(String name) {
    return 'Automatisch: $name';
  }

  @override
  String get nameRequired => 'Geef het ingrediënt een naam.';

  @override
  String get addPrep => 'Voorbereiding toevoegen';

  @override
  String get editPrep => 'Voorbereiding bewerken';

  @override
  String get prepText => 'Wat te doen voor het koken';

  @override
  String get textRequired => 'Schrijf op wat er moet gebeuren.';

  @override
  String get addStep => 'Stap toevoegen';

  @override
  String get editStep => 'Stap bewerken';

  @override
  String get stepTitle => 'Titel (optioneel)';

  @override
  String get instruction => 'Uitleg';

  @override
  String get timerMinutes => 'Timer in minuten (optioneel)';

  @override
  String get usedIngredients => 'Ingrediënten in deze stap';

  @override
  String timer(String minutes) {
    return 'Timer $minutes min';
  }

  @override
  String get reorder => 'Sleep om te ordenen';

  @override
  String get startCooking => 'Begin met koken';

  @override
  String get resumeCooking => 'Verder koken';

  @override
  String get continueCooking => 'Verder koken';

  @override
  String sessionProgress(int step, int total) {
    return 'Stap $step van $total';
  }

  @override
  String get sessionPreparing => 'Voorbereiden';

  @override
  String get otherSessionTitle => 'Het andere recept stoppen?';

  @override
  String otherSessionMessage(String title) {
    return 'Je bent nog bezig met $title. Als je dit recept begint, stoppen dat recept en de timers ervan.';
  }

  @override
  String get stopAndStart => 'Stoppen en beginnen';

  @override
  String readyCount(int done, int total) {
    return '$done van $total klaar';
  }

  @override
  String get checkIngredients => 'Zet de ingrediënten klaar';

  @override
  String get startSteps => 'Begin met stap 1';

  @override
  String get previousStep => 'Vorige';

  @override
  String get nextStep => 'Volgende stap';

  @override
  String get finish => 'Klaar';

  @override
  String get backToPreparation => 'Voorbereiding';

  @override
  String get stopCooking => 'Stoppen met koken';

  @override
  String get stopCookingTitle => 'Stoppen met koken?';

  @override
  String get stopCookingMessage =>
      'Je voortgang en timers voor dit recept worden verwijderd.';

  @override
  String startTimer(String time) {
    return 'Start timer · $time';
  }

  @override
  String get addTimer => 'Timer toevoegen';

  @override
  String get timerName => 'Naam van de timer';

  @override
  String get timerLength => 'Minuten';

  @override
  String get timers => 'Timers';

  @override
  String pauseTimer(String name) {
    return '$name pauzeren';
  }

  @override
  String resumeTimer(String name) {
    return '$name hervatten';
  }

  @override
  String removeTimer(String name) {
    return '$name verwijderen';
  }

  @override
  String get timerPaused => 'Gepauzeerd';

  @override
  String get timerDone => 'De tijd is om';

  @override
  String timerOverdue(String time) {
    return '$time geleden';
  }

  @override
  String timerFinished(String name) {
    return '$name: de tijd is om';
  }

  @override
  String get stopSound => 'OK';

  @override
  String get timerChannel => 'Kookwekkers';

  @override
  String get timerChannelInfo => 'Laat weten wanneer een kookwekker afloopt.';

  @override
  String timerNotice(String recipe) {
    return 'De timer voor $recipe is afgelopen.';
  }

  @override
  String get exactTitle => 'Timers op tijd laten afgaan?';

  @override
  String get exactMessage =>
      'Android kan timers minuten later laten afgaan als de app gesloten is. Sta \"Wekkers en herinneringen\" toe voor Recipe Flow, dan gaan ze op tijd af. Zolang de app open is, gaan timers altijd op tijd af.';

  @override
  String get openSettings => 'Instellingen openen';

  @override
  String get notNow => 'Niet nu';

  @override
  String get noNotifications =>
      'Zonder meldingen gaan timers alleen af als de app open is.';

  @override
  String get finishTitle => 'Eet smakelijk!';

  @override
  String get finishMessage => 'Hoe ging het?';

  @override
  String get finishTimers => 'Hiermee stoppen ook de timers die nog lopen.';

  @override
  String get rating => 'Beoordeling';

  @override
  String stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sterren',
      one: '1 ster',
    );
    return '$_temp0';
  }

  @override
  String get cookingNotes => 'Notities voor de volgende keer';

  @override
  String get saveAndClose => 'Opslaan en sluiten';

  @override
  String get history => 'Eerder gekookt';

  @override
  String get noSession => 'Je bent nu niets aan het koken.';

  @override
  String get backHome => 'Terug naar home';

  @override
  String get photo => 'Foto';

  @override
  String get video => 'Video';

  @override
  String get fileMissing => 'Dit bestand ontbreekt of kan niet worden getoond.';

  @override
  String get media => 'Foto\'s en video\'s';

  @override
  String get addMedia => 'Foto, video of link toevoegen';

  @override
  String get takePhoto => 'Een foto maken';

  @override
  String get choosePhoto => 'Een foto kiezen';

  @override
  String get recordVideo => 'Een video opnemen';

  @override
  String get chooseVideo => 'Een video kiezen';

  @override
  String get addLink => 'Een link toevoegen';

  @override
  String get largeVideoTitle => 'Deze grote video toevoegen?';

  @override
  String largeVideoMessage(int size) {
    return 'De video neemt $size MB in en maakt ook back-ups groter.';
  }

  @override
  String get mediaFailed =>
      'Dit bestand kon niet worden toegevoegd. Controleer of je telefoon genoeg vrije ruimte heeft.';

  @override
  String get coverPhoto => 'Omslagfoto';

  @override
  String get useAsCover => 'Als omslagfoto gebruiken';

  @override
  String get remove => 'Verwijderen';

  @override
  String get linkFailed => 'Geen app kon deze link openen.';

  @override
  String get copy => 'Kopiëren';

  @override
  String get play => 'Afspelen';

  @override
  String get pause => 'Pauzeren';
}
