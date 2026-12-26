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

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get discard => 'Discard';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get done => 'Done';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loadFailed => 'This could not be loaded.';

  @override
  String get actionFailed => 'That did not work. Nothing was changed.';

  @override
  String get addRecipe => 'Add recipe';

  @override
  String get addSamples => 'Add sample recipes';

  @override
  String get samplesAdded => 'Sample recipes added.';

  @override
  String get homeRecent => 'Recent recipes';

  @override
  String get homeFavourites => 'Favourites';

  @override
  String get homeUnfinished => 'Unfinished edits';

  @override
  String get untitled => 'Untitled recipe';

  @override
  String get searchHint => 'Search recipes or ingredients';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get anyOption => 'Any';

  @override
  String get noResultsTitle => 'Nothing found';

  @override
  String get noResultsMessage => 'No recipe matches your search and filters.';

  @override
  String get sort => 'Sort by';

  @override
  String get sortName => 'Name';

  @override
  String get sortNewest => 'Recently added';

  @override
  String get sortLastCooked => 'Last cooked';

  @override
  String get filterTime => 'Total time';

  @override
  String upToMinutes(int minutes) {
    return 'Up to $minutes min';
  }

  @override
  String get category => 'Category';

  @override
  String get cuisine => 'Cuisine';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get categoryBreakfast => 'Breakfast';

  @override
  String get categoryLunch => 'Lunch';

  @override
  String get categoryDinner => 'Dinner';

  @override
  String get categorySoup => 'Soup';

  @override
  String get categorySalad => 'Salad';

  @override
  String get categorySide => 'Side dish';

  @override
  String get categoryDessert => 'Dessert';

  @override
  String get categoryBaking => 'Baking';

  @override
  String get categorySnack => 'Snack';

  @override
  String get categoryDrink => 'Drink';

  @override
  String get aisleProduce => 'Fruit and vegetables';

  @override
  String get aisleMeatAndFish => 'Meat and fish';

  @override
  String get aisleDairyAndEggs => 'Dairy and eggs';

  @override
  String get aisleBakery => 'Bakery';

  @override
  String get aislePantry => 'Pantry';

  @override
  String get aisleSpices => 'Herbs and spices';

  @override
  String get aisleFrozen => 'Frozen';

  @override
  String get aisleDrinks => 'Drinks';

  @override
  String get aisleOther => 'Other';

  @override
  String get unitTsp => 'tsp';

  @override
  String get unitTbsp => 'tbsp';

  @override
  String unitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cups',
      one: 'cup',
    );
    return '$_temp0';
  }

  @override
  String unitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pieces',
      one: 'piece',
    );
    return '$_temp0';
  }

  @override
  String unitClove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cloves',
      one: 'clove',
    );
    return '$_temp0';
  }

  @override
  String unitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'slices',
      one: 'slice',
    );
    return '$_temp0';
  }

  @override
  String unitCan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cans',
      one: 'can',
    );
    return '$_temp0';
  }

  @override
  String unitBunch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bunches',
      one: 'bunch',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get draft => 'Draft';

  @override
  String get favourite => 'Favourite';

  @override
  String get addFavourite => 'Add to favourites';

  @override
  String get removeFavourite => 'Remove from favourites';

  @override
  String get recipeGone => 'This recipe no longer exists.';

  @override
  String portions(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount portions',
      one: '1 portion',
    );
    return '$_temp0';
  }

  @override
  String get fewerPortions => 'Fewer portions';

  @override
  String get morePortions => 'More portions';

  @override
  String prepTime(int minutes) {
    return 'Preparing $minutes min';
  }

  @override
  String cookTime(int minutes) {
    return 'Cooking $minutes min';
  }

  @override
  String get optional => 'optional';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get preparation => 'Preparation';

  @override
  String get steps => 'Steps';

  @override
  String stepNumber(int number) {
    return 'Step $number';
  }

  @override
  String source(String site) {
    return 'Source: $site';
  }

  @override
  String get moreActions => 'More actions';

  @override
  String get duplicate => 'Duplicate';

  @override
  String copyOf(String title) {
    return '$title (copy)';
  }

  @override
  String get duplicated => 'Recipe duplicated.';

  @override
  String get deleteRecipeTitle => 'Delete this recipe?';

  @override
  String get deleteRecipeMessage =>
      'The recipe, its photos and its cooking history will be deleted. This cannot be undone.';

  @override
  String get deleted => 'Recipe deleted.';

  @override
  String get draftHint =>
      'This recipe is still a draft. Add a title and at least one step with an instruction to cook it.';

  @override
  String get newRecipe => 'New recipe';

  @override
  String get editRecipe => 'Edit recipe';

  @override
  String get textLanguage => 'Language of the text';

  @override
  String get restoredDraft => 'Your unsaved changes are back.';

  @override
  String get basics => 'Basics';

  @override
  String get title => 'Title';

  @override
  String get titleRequired => 'Give the recipe a title.';

  @override
  String get description => 'Description';

  @override
  String get servings => 'Portions';

  @override
  String get prepMinutes => 'Preparing (min)';

  @override
  String get cookMinutes => 'Cooking (min)';

  @override
  String get sourceUrl => 'Web address of the source';

  @override
  String get invalidUrl => 'Enter an address that starts with https://';

  @override
  String get invalidNumber => 'Enter a number above zero.';

  @override
  String get unsavedTitle => 'Save your changes?';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get saveFailed =>
      'The recipe could not be saved. Your changes are still here.';

  @override
  String get addIngredient => 'Add ingredient';

  @override
  String get editIngredient => 'Edit ingredient';

  @override
  String get ingredientName => 'Name';

  @override
  String get amount => 'Amount';

  @override
  String get amountHint => '2, 1/2 or a pinch';

  @override
  String get unit => 'Unit';

  @override
  String get noUnit => 'None';

  @override
  String get optionalIngredient => 'Optional ingredient';

  @override
  String get notes => 'Notes';

  @override
  String get aisle => 'Section in the shop';

  @override
  String automaticChoice(String name) {
    return 'Automatic: $name';
  }

  @override
  String get nameRequired => 'Give the ingredient a name.';

  @override
  String get addPrep => 'Add preparation';

  @override
  String get editPrep => 'Edit preparation';

  @override
  String get prepText => 'What to do before cooking';

  @override
  String get textRequired => 'Write what to do.';

  @override
  String get addStep => 'Add step';

  @override
  String get editStep => 'Edit step';

  @override
  String get stepTitle => 'Title (optional)';

  @override
  String get instruction => 'Instruction';

  @override
  String get timerMinutes => 'Timer in minutes (optional)';

  @override
  String get usedIngredients => 'Ingredients in this step';

  @override
  String timer(String minutes) {
    return 'Timer $minutes min';
  }

  @override
  String get reorder => 'Drag to reorder';

  @override
  String get startCooking => 'Start cooking';

  @override
  String get resumeCooking => 'Resume cooking';

  @override
  String get continueCooking => 'Continue cooking';

  @override
  String sessionProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get sessionPreparing => 'Preparing';

  @override
  String get otherSessionTitle => 'Stop the other recipe?';

  @override
  String otherSessionMessage(String title) {
    return 'You are still cooking $title. Starting this recipe stops it and its timers.';
  }

  @override
  String get stopAndStart => 'Stop it and start';

  @override
  String readyCount(int done, int total) {
    return '$done of $total ready';
  }

  @override
  String get checkIngredients => 'Get the ingredients ready';

  @override
  String get startSteps => 'Start with step 1';

  @override
  String get previousStep => 'Previous';

  @override
  String get nextStep => 'Next step';

  @override
  String get finish => 'Finish';

  @override
  String get backToPreparation => 'Preparation';

  @override
  String get stopCooking => 'Stop cooking';

  @override
  String get stopCookingTitle => 'Stop cooking?';

  @override
  String get stopCookingMessage =>
      'Your progress and timers for this recipe will be removed.';

  @override
  String startTimer(String time) {
    return 'Start timer · $time';
  }

  @override
  String get addTimer => 'Add timer';

  @override
  String get timerName => 'Name of the timer';

  @override
  String get timerLength => 'Minutes';

  @override
  String get timers => 'Timers';

  @override
  String pauseTimer(String name) {
    return 'Pause $name';
  }

  @override
  String resumeTimer(String name) {
    return 'Resume $name';
  }

  @override
  String removeTimer(String name) {
    return 'Remove $name';
  }

  @override
  String get timerPaused => 'Paused';

  @override
  String get timerDone => 'Time is up';

  @override
  String timerOverdue(String time) {
    return '$time ago';
  }

  @override
  String timerFinished(String name) {
    return '$name: time is up';
  }

  @override
  String get stopSound => 'OK';

  @override
  String get timerChannel => 'Cooking timers';

  @override
  String get timerChannelInfo => 'Tells you when a cooking timer is finished.';

  @override
  String timerNotice(String recipe) {
    return 'The timer for $recipe is finished.';
  }

  @override
  String get exactTitle => 'Let timers ring on time?';

  @override
  String get exactMessage =>
      'Android may delay timers by several minutes when the app is closed. Allow \"Alarms & reminders\" for Recipe Flow to have them ring on time. Timers always ring on time while the app is open.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get notNow => 'Not now';

  @override
  String get noNotifications =>
      'Without notifications, timers only ring while the app is open.';

  @override
  String get finishTitle => 'Enjoy your meal!';

  @override
  String get finishMessage => 'How did it go?';

  @override
  String get finishTimers =>
      'Finishing also stops the timers that are still running.';

  @override
  String get rating => 'Rating';

  @override
  String stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get cookingNotes => 'Notes for next time';

  @override
  String get saveAndClose => 'Save and close';

  @override
  String get history => 'Cooked before';

  @override
  String get noSession => 'You are not cooking anything right now.';

  @override
  String get backHome => 'Back to home';

  @override
  String get photo => 'Photo';

  @override
  String get video => 'Video';

  @override
  String get fileMissing => 'This file is missing or cannot be shown.';

  @override
  String get media => 'Photos and videos';

  @override
  String get addMedia => 'Add photo, video or link';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get choosePhoto => 'Choose a photo';

  @override
  String get recordVideo => 'Record a video';

  @override
  String get chooseVideo => 'Choose a video';

  @override
  String get addLink => 'Add a link';

  @override
  String get largeVideoTitle => 'Add this large video?';

  @override
  String largeVideoMessage(int size) {
    return 'It takes up $size MB and also makes backups larger.';
  }

  @override
  String get mediaFailed =>
      'This file could not be added. Check that your phone has enough free space.';

  @override
  String get coverPhoto => 'Cover photo';

  @override
  String get useAsCover => 'Use as cover photo';

  @override
  String get remove => 'Remove';

  @override
  String get linkFailed => 'No app could open this link.';

  @override
  String get copy => 'Copy';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get addItem => 'Add item';

  @override
  String get editItem => 'Edit item';

  @override
  String get itemName => 'Item';

  @override
  String get automatic => 'Automatic';

  @override
  String get share => 'Share';

  @override
  String get removeTicked => 'Remove ticked items';

  @override
  String get clearList => 'Clear the list';

  @override
  String get clearListTitle => 'Clear the list?';

  @override
  String get clearListMessage =>
      'All items will be removed from the shopping list.';

  @override
  String get inTheBasket => 'In the basket';

  @override
  String actionsFor(String name) {
    return 'Actions for $name';
  }

  @override
  String get addToList => 'Add to shopping list';

  @override
  String get addToListHint => 'Untick what you already have at home.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items',
      one: 'Add 1 item',
    );
    return '$_temp0';
  }

  @override
  String addedToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added to the shopping list.',
      one: '1 item added to the shopping list.',
    );
    return '$_temp0';
  }

  @override
  String get backup => 'Backup';

  @override
  String get backupMake => 'Make a backup';

  @override
  String get backupHint =>
      'Saves everything in one file. Keep it somewhere other than this phone.';

  @override
  String get backupWarning =>
      'The file contains all your recipes, photos and videos, and is not protected by a password. Videos may show where they were recorded.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get backupBusy => 'Making the backup…';

  @override
  String get backupDone => 'Backup saved.';

  @override
  String backupDoneMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Backup saved. $count photos or videos were missing and are not in it.',
      one: 'Backup saved. 1 photo or video was missing and is not in it.',
    );
    return '$_temp0';
  }

  @override
  String get backupFailed =>
      'The backup could not be saved. Check that there is enough free space.';

  @override
  String get restore => 'Restore a backup';

  @override
  String get restoreChecking => 'Checking the backup…';

  @override
  String get restoreInvalid =>
      'This file is damaged or is not a Recipe Flow backup. Nothing was changed.';

  @override
  String get restoreNewer =>
      'This backup was made by a newer version of Recipe Flow. Update the app first.';

  @override
  String get restoreNoSpace =>
      'The backup could not be read. Check that there is enough free space.';

  @override
  String get restoreBusy => 'Restoring…';

  @override
  String get restoreFailed => 'Restoring failed. Nothing was changed.';

  @override
  String get restoreDone => 'The backup has been restored.';

  @override
  String backupFrom(String date) {
    return 'Backup of $date';
  }

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes',
      one: '1 recipe',
    );
    return '$_temp0';
  }

  @override
  String mediaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos and videos',
      one: '1 photo or video',
    );
    return '$_temp0';
  }

  @override
  String missingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos or videos were missing when it was made',
      one: '1 photo or video was missing when it was made',
    );
    return '$_temp0';
  }

  @override
  String get restoreHow => 'How to restore';

  @override
  String get mergeOption => 'Add to my recipes';

  @override
  String get mergeHint =>
      'Keeps what is on this phone and adds what is missing.';

  @override
  String get replaceOption => 'Replace everything';

  @override
  String get replaceHint =>
      'Deletes what is on this phone and puts the backup in its place.';

  @override
  String get replaceTitle => 'Replace everything?';

  @override
  String get replaceMessage =>
      'All recipes, photos, videos, cooking history and the shopping list on this phone are deleted. This cannot be undone.';

  @override
  String get replaceAll => 'Replace';

  @override
  String conflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes are different in the backup',
      one: '1 recipe is different in the backup',
    );
    return '$_temp0';
  }

  @override
  String get keepMine => 'Keep the one on this phone';

  @override
  String get useBackup => 'Use the one from the backup';

  @override
  String get keepBoth => 'Keep both';

  @override
  String get importOption => 'Import from text, photo or subtitles';

  @override
  String get importRecipe => 'Import a recipe';

  @override
  String get importIntro =>
      'Paste a recipe or a transcript, or take a photo of a recipe. This phone reads it; nothing is sent anywhere. You check everything before it is saved.';

  @override
  String get chooseSubtitles => 'Choose subtitles';

  @override
  String get recipeText => 'Recipe or transcript';

  @override
  String get creator => 'Made by (optional)';

  @override
  String get youtubeHint =>
      'The app does not open the video itself. An AI app that can watch YouTube, such as Gemini, can write down the recipe: share the question below, copy the whole answer and choose Paste here. You can also paste the transcript of the video.';

  @override
  String get importContinue => 'Continue and check';

  @override
  String get readingPhoto => 'Reading the photo…';

  @override
  String get aiWorking =>
      'The AI on this phone is sorting the recipe. This can take a minute.';

  @override
  String get oneMoment => 'One moment…';

  @override
  String get photoNotRead =>
      'The photo could not be read. Type or paste the text instead.';

  @override
  String get noTextInPhoto =>
      'No text was found in the photo. Try again with more light, from straight above.';

  @override
  String get notATextFile => 'This file cannot be read as text.';

  @override
  String get nothingToImport => 'Add a text or a link first.';

  @override
  String get tooLongForAi =>
      'This text is too long for the AI on this phone, so the app read it without AI.';

  @override
  String get aiFailed =>
      'The AI could not read this, so the app read it without AI.';

  @override
  String get chooseRecipe => 'Which recipe?';

  @override
  String get stopImport => 'Stop importing?';

  @override
  String get stopImportMessage => 'The text on this page is not kept.';

  @override
  String get aiTitle => 'AI on this phone';

  @override
  String get aiUse => 'Use the AI on this phone';

  @override
  String get aiUseHint => 'Works without internet. Can make mistakes.';

  @override
  String get aiUnavailable =>
      'Not available on this phone. The app recognises headings, amounts and numbered steps instead.';

  @override
  String get aiDownloadable => 'Available after a download by Android.';

  @override
  String get aiDownloading => 'Android is downloading the model…';

  @override
  String get aiAvailable => 'Ready to use. Works without internet.';

  @override
  String get aiDownloadTitle => 'Download the AI model?';

  @override
  String get aiDownloadMessage =>
      'Android downloads the model from Google. It can be large, so use Wi-Fi. After that it works without internet, and your recipes stay on this phone.';

  @override
  String get download => 'Download';

  @override
  String get importPrivacy =>
      'You can import text, photos and subtitles (SRT or VTT). They are read on this phone, and the app keeps no copy of the original. The app has no access to the internet.';

  @override
  String get reviewTitle => 'Check the imported recipe';

  @override
  String get reviewMessage =>
      'Compare amounts, times and temperatures with the original. Nothing is saved to your recipes until you choose Save.';

  @override
  String get titleUnknown => 'No title found';

  @override
  String get servingsUnknown => 'Number of portions unknown';

  @override
  String get timesUnknown => 'Preparation and cooking time unknown';

  @override
  String get ingredientsUnknown => 'No ingredients found';

  @override
  String get stepsUnknown => 'No steps found';

  @override
  String get showSource => 'Show the original text';

  @override
  String recipeNumber(int number) {
    return 'Recipe $number';
  }

  @override
  String amountsUnknown(String names) {
    return 'Amount unknown: $names';
  }

  @override
  String stepsDoubtful(String steps) {
    return 'These steps mention a number that is not in the text: $steps';
  }

  @override
  String get paste => 'Paste';

  @override
  String get askAi => 'Ask an AI for a recipe';

  @override
  String get askAiIntro =>
      'Use any AI app you like, such as ChatGPT or Gemini:\n1. Describe what you want below, or put a recipe there.\n2. Copy the question and paste it in the AI app.\n3. Copy the whole answer, come back here and choose Paste.';

  @override
  String get askAiRequest => 'What do you want to cook?';

  @override
  String get askAiHint =>
      'For example: a quick vegetarian pasta for 2, without mushrooms';

  @override
  String get askAiPrivacy =>
      'Recipe Flow sends nothing. The AI app sees what you paste there.';

  @override
  String get askAiEmpty => 'Describe the recipe first.';

  @override
  String get askAiCopy => 'Copy question';

  @override
  String get askAiNext =>
      'Copied. Paste it in your AI app, then paste the answer here.';

  @override
  String get nothingCopied => 'There is no copied text to paste.';

  @override
  String get chatAnswerIncomplete =>
      'This answer is not complete. Copy the whole answer, or ask the AI to give it again.';

  @override
  String get reviewChatAi =>
      'An AI wrote this recipe and can make mistakes. Check amounts, times, temperatures and allergens. Nothing is saved to your recipes until you choose Save.';

  @override
  String get askAboutVideo => 'Ask an AI about this video';
}
