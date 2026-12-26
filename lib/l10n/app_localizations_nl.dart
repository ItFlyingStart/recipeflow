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

  @override
  String get addItem => 'Product toevoegen';

  @override
  String get editItem => 'Product bewerken';

  @override
  String get itemName => 'Product';

  @override
  String get automatic => 'Automatisch';

  @override
  String get share => 'Delen';

  @override
  String get removeTicked => 'Afgevinkte producten verwijderen';

  @override
  String get clearList => 'Lijst leegmaken';

  @override
  String get clearListTitle => 'De lijst leegmaken?';

  @override
  String get clearListMessage =>
      'Alle producten worden van de boodschappenlijst verwijderd.';

  @override
  String get inTheBasket => 'In het mandje';

  @override
  String actionsFor(String name) {
    return 'Acties voor $name';
  }

  @override
  String get addToList => 'Op de boodschappenlijst';

  @override
  String get addToListHint => 'Haal het vinkje weg bij wat je al in huis hebt.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count producten toevoegen',
      one: '1 product toevoegen',
    );
    return '$_temp0';
  }

  @override
  String addedToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count producten op de boodschappenlijst gezet.',
      one: '1 product op de boodschappenlijst gezet.',
    );
    return '$_temp0';
  }

  @override
  String get backup => 'Back-up';

  @override
  String get backupMake => 'Back-up maken';

  @override
  String get backupHint =>
      'Bewaart alles in één bestand. Zet het ergens anders dan op deze telefoon.';

  @override
  String get backupWarning =>
      'Het bestand bevat al je recepten, foto\'s en video\'s en is niet beveiligd met een wachtwoord. In video\'s kan staan waar ze zijn opgenomen.';

  @override
  String get continueLabel => 'Doorgaan';

  @override
  String get backupBusy => 'Back-up maken…';

  @override
  String get backupDone => 'Back-up opgeslagen.';

  @override
  String backupDoneMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Back-up opgeslagen. $count foto\'\'s of video\'\'s ontbraken en zitten er niet in.',
      one: 'Back-up opgeslagen. 1 foto of video ontbrak en zit er niet in.',
    );
    return '$_temp0';
  }

  @override
  String get backupFailed =>
      'De back-up kon niet worden opgeslagen. Controleer of er genoeg vrije ruimte is.';

  @override
  String get restore => 'Back-up terugzetten';

  @override
  String get restoreChecking => 'Back-up controleren…';

  @override
  String get restoreInvalid =>
      'Dit bestand is beschadigd of is geen back-up van Recipe Flow. Er is niets veranderd.';

  @override
  String get restoreNewer =>
      'Deze back-up is gemaakt met een nieuwere versie van Recipe Flow. Werk eerst de app bij.';

  @override
  String get restoreNoSpace =>
      'De back-up kon niet worden gelezen. Controleer of er genoeg vrije ruimte is.';

  @override
  String get restoreBusy => 'Terugzetten…';

  @override
  String get restoreFailed => 'Terugzetten is mislukt. Er is niets veranderd.';

  @override
  String get restoreDone => 'De back-up is teruggezet.';

  @override
  String backupFrom(String date) {
    return 'Back-up van $date';
  }

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten',
      one: '1 recept',
    );
    return '$_temp0';
  }

  @override
  String mediaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'\'s en video\'\'s',
      one: '1 foto of video',
    );
    return '$_temp0';
  }

  @override
  String missingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count foto\'\'s of video\'\'s ontbraken toen de back-up werd gemaakt',
      one: '1 foto of video ontbrak toen de back-up werd gemaakt',
    );
    return '$_temp0';
  }

  @override
  String get restoreHow => 'Hoe terugzetten';

  @override
  String get mergeOption => 'Aan mijn recepten toevoegen';

  @override
  String get mergeHint =>
      'Houdt wat op deze telefoon staat en vult aan wat ontbreekt.';

  @override
  String get replaceOption => 'Alles vervangen';

  @override
  String get replaceHint =>
      'Verwijdert wat op deze telefoon staat en zet de back-up ervoor in de plaats.';

  @override
  String get replaceTitle => 'Alles vervangen?';

  @override
  String get replaceMessage =>
      'Alle recepten, foto\'s, video\'s, kookgeschiedenis en de boodschappenlijst op deze telefoon worden verwijderd. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get replaceAll => 'Vervangen';

  @override
  String conflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten zijn anders in de back-up',
      one: '1 recept is anders in de back-up',
    );
    return '$_temp0';
  }

  @override
  String get keepMine => 'Dat van deze telefoon houden';

  @override
  String get useBackup => 'Dat uit de back-up gebruiken';

  @override
  String get keepBoth => 'Allebei houden';

  @override
  String get importOption => 'Importeren uit tekst, foto of ondertiteling';

  @override
  String get importRecipe => 'Recept importeren';

  @override
  String get importIntro =>
      'Plak een recept of een transcript, of maak een foto van een recept. Deze telefoon leest het; er wordt niets verstuurd. Je controleert alles voordat het wordt opgeslagen.';

  @override
  String get chooseSubtitles => 'Ondertiteling kiezen';

  @override
  String get recipeText => 'Recept of transcript';

  @override
  String get creator => 'Gemaakt door (optioneel)';

  @override
  String get youtubeHint =>
      'De app opent de video zelf niet. Een AI-app die YouTube kan bekijken, zoals Gemini, kan het recept opschrijven: deel de vraag hieronder, kopieer het hele antwoord en kies hier Plakken. Je kunt ook het transcript van de video plakken.';

  @override
  String get importContinue => 'Verder en controleren';

  @override
  String get readingPhoto => 'De foto wordt gelezen…';

  @override
  String get aiWorking =>
      'De AI op deze telefoon zet het recept op een rij. Dit kan een minuut duren.';

  @override
  String get oneMoment => 'Een ogenblik…';

  @override
  String get photoNotRead =>
      'De foto kon niet worden gelezen. Typ of plak de tekst.';

  @override
  String get noTextInPhoto =>
      'Er is geen tekst gevonden in de foto. Probeer het opnieuw met meer licht, recht van boven.';

  @override
  String get notATextFile => 'Dit bestand kan niet als tekst worden gelezen.';

  @override
  String get nothingToImport => 'Voeg eerst een tekst of een link toe.';

  @override
  String get tooLongForAi =>
      'Deze tekst is te lang voor de AI op deze telefoon. De app heeft hem zonder AI gelezen.';

  @override
  String get aiFailed =>
      'De AI kon dit niet lezen. De app heeft het zonder AI gelezen.';

  @override
  String get chooseRecipe => 'Welk recept?';

  @override
  String get stopImport => 'Stoppen met importeren?';

  @override
  String get stopImportMessage => 'De tekst op deze pagina wordt niet bewaard.';

  @override
  String get aiTitle => 'AI op deze telefoon';

  @override
  String get aiUse => 'AI op deze telefoon gebruiken';

  @override
  String get aiUseHint => 'Werkt zonder internet. Kan fouten maken.';

  @override
  String get aiUnavailable =>
      'Niet beschikbaar op deze telefoon. De app herkent in plaats daarvan kopjes, hoeveelheden en genummerde stappen.';

  @override
  String get aiDownloadable => 'Beschikbaar na een download door Android.';

  @override
  String get aiDownloading => 'Android downloadt het model…';

  @override
  String get aiAvailable => 'Klaar voor gebruik. Werkt zonder internet.';

  @override
  String get aiDownloadTitle => 'AI-model downloaden?';

  @override
  String get aiDownloadMessage =>
      'Android downloadt het model van Google. Het kan groot zijn, dus gebruik wifi. Daarna werkt het zonder internet, en blijven je recepten op deze telefoon.';

  @override
  String get download => 'Downloaden';

  @override
  String get importPrivacy =>
      'Je kunt tekst, foto\'s en ondertiteling (SRT of VTT) importeren. Ze worden op deze telefoon gelezen, en de app bewaart geen kopie van het origineel. De app heeft geen toegang tot internet.';

  @override
  String get reviewTitle => 'Controleer het geïmporteerde recept';

  @override
  String get reviewMessage =>
      'Vergelijk hoeveelheden, tijden en temperaturen met het origineel. Er komt niets bij je recepten totdat je Opslaan kiest.';

  @override
  String get titleUnknown => 'Geen titel gevonden';

  @override
  String get servingsUnknown => 'Aantal porties onbekend';

  @override
  String get timesUnknown => 'Voorbereidings- en kooktijd onbekend';

  @override
  String get ingredientsUnknown => 'Geen ingrediënten gevonden';

  @override
  String get stepsUnknown => 'Geen stappen gevonden';

  @override
  String get showSource => 'Oorspronkelijke tekst tonen';

  @override
  String recipeNumber(int number) {
    return 'Recept $number';
  }

  @override
  String amountsUnknown(String names) {
    return 'Hoeveelheid onbekend: $names';
  }

  @override
  String stepsDoubtful(String steps) {
    return 'Deze stappen noemen een getal dat niet in de tekst staat: $steps';
  }

  @override
  String get paste => 'Plakken';

  @override
  String get askAi => 'Een AI om een recept vragen';

  @override
  String get askAiIntro =>
      'Gebruik een AI-app naar keuze, zoals ChatGPT of Gemini:\n1. Beschrijf hieronder wat je wilt, of zet er een recept neer.\n2. Kopieer de vraag en plak die in de AI-app.\n3. Kopieer het hele antwoord, kom hier terug en kies Plakken.';

  @override
  String get askAiRequest => 'Wat wil je koken?';

  @override
  String get askAiHint =>
      'Bijvoorbeeld: een snelle vegetarische pasta voor 2, zonder champignons';

  @override
  String get askAiPrivacy =>
      'Recipe Flow verstuurt niets. De AI-app ziet wat je daar plakt.';

  @override
  String get askAiEmpty => 'Beschrijf eerst het recept.';

  @override
  String get askAiCopy => 'Vraag kopiëren';

  @override
  String get askAiNext =>
      'Gekopieerd. Plak de vraag in je AI-app en plak daarna het antwoord hier.';

  @override
  String get nothingCopied => 'Er is geen gekopieerde tekst om te plakken.';

  @override
  String get chatAnswerIncomplete =>
      'Dit antwoord is niet compleet. Kopieer het hele antwoord, of vraag de AI om het opnieuw te geven.';

  @override
  String get reviewChatAi =>
      'Een AI heeft dit recept geschreven en kan fouten maken. Controleer hoeveelheden, tijden, temperaturen en allergenen. Er komt niets bij je recepten totdat je Opslaan kiest.';

  @override
  String get askAboutVideo => 'Een AI vragen over deze video';
}
