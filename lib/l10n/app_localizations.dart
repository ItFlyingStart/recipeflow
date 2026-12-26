import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_nl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('nl'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipe Flow'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get navRecipes;

  /// No description provided for @navShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get navShopping;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @damagedData.
  ///
  /// In en, this message translates to:
  /// **'Your recipes could not be read. The damaged file has been kept and the app started with an empty cookbook.'**
  String get damagedData;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cookbook is empty'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Recipes you save will appear here.'**
  String get homeEmptyMessage;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'My recipes'**
  String get libraryTitle;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Recipes you save will appear here.'**
  String get libraryEmptyMessage;

  /// No description provided for @shoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get shoppingTitle;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to buy'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your shopping list is empty.'**
  String get shoppingEmptyMessage;

  /// No description provided for @followDevice.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get followDevice;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// No description provided for @textLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textLarge;

  /// No description provided for @textExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textExtraLarge;

  /// No description provided for @settingsLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get settingsLicences;

  /// No description provided for @settingsFailed.
  ///
  /// In en, this message translates to:
  /// **'The setting could not be saved.'**
  String get settingsFailed;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'This could not be loaded.'**
  String get loadFailed;

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Nothing was changed.'**
  String get actionFailed;

  /// No description provided for @addRecipe.
  ///
  /// In en, this message translates to:
  /// **'Add recipe'**
  String get addRecipe;

  /// No description provided for @addSamples.
  ///
  /// In en, this message translates to:
  /// **'Add sample recipes'**
  String get addSamples;

  /// No description provided for @samplesAdded.
  ///
  /// In en, this message translates to:
  /// **'Sample recipes added.'**
  String get samplesAdded;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent recipes'**
  String get homeRecent;

  /// No description provided for @homeFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get homeFavourites;

  /// No description provided for @homeUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Unfinished edits'**
  String get homeUnfinished;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled recipe'**
  String get untitled;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search recipes or ingredients'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @anyOption.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get anyOption;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get noResultsTitle;

  /// No description provided for @noResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'No recipe matches your search and filters.'**
  String get noResultsMessage;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sort;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get sortNewest;

  /// No description provided for @sortLastCooked.
  ///
  /// In en, this message translates to:
  /// **'Last cooked'**
  String get sortLastCooked;

  /// No description provided for @filterTime.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get filterTime;

  /// No description provided for @upToMinutes.
  ///
  /// In en, this message translates to:
  /// **'Up to {minutes} min'**
  String upToMinutes(int minutes);

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @cuisine.
  ///
  /// In en, this message translates to:
  /// **'Cuisine'**
  String get cuisine;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @categoryBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get categoryBreakfast;

  /// No description provided for @categoryLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get categoryLunch;

  /// No description provided for @categoryDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get categoryDinner;

  /// No description provided for @categorySoup.
  ///
  /// In en, this message translates to:
  /// **'Soup'**
  String get categorySoup;

  /// No description provided for @categorySalad.
  ///
  /// In en, this message translates to:
  /// **'Salad'**
  String get categorySalad;

  /// No description provided for @categorySide.
  ///
  /// In en, this message translates to:
  /// **'Side dish'**
  String get categorySide;

  /// No description provided for @categoryDessert.
  ///
  /// In en, this message translates to:
  /// **'Dessert'**
  String get categoryDessert;

  /// No description provided for @categoryBaking.
  ///
  /// In en, this message translates to:
  /// **'Baking'**
  String get categoryBaking;

  /// No description provided for @categorySnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get categorySnack;

  /// No description provided for @categoryDrink.
  ///
  /// In en, this message translates to:
  /// **'Drink'**
  String get categoryDrink;

  /// No description provided for @aisleProduce.
  ///
  /// In en, this message translates to:
  /// **'Fruit and vegetables'**
  String get aisleProduce;

  /// No description provided for @aisleMeatAndFish.
  ///
  /// In en, this message translates to:
  /// **'Meat and fish'**
  String get aisleMeatAndFish;

  /// No description provided for @aisleDairyAndEggs.
  ///
  /// In en, this message translates to:
  /// **'Dairy and eggs'**
  String get aisleDairyAndEggs;

  /// No description provided for @aisleBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get aisleBakery;

  /// No description provided for @aislePantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get aislePantry;

  /// No description provided for @aisleSpices.
  ///
  /// In en, this message translates to:
  /// **'Herbs and spices'**
  String get aisleSpices;

  /// No description provided for @aisleFrozen.
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get aisleFrozen;

  /// No description provided for @aisleDrinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get aisleDrinks;

  /// No description provided for @aisleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aisleOther;

  /// No description provided for @unitTsp.
  ///
  /// In en, this message translates to:
  /// **'tsp'**
  String get unitTsp;

  /// No description provided for @unitTbsp.
  ///
  /// In en, this message translates to:
  /// **'tbsp'**
  String get unitTbsp;

  /// No description provided for @unitCup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{cup} other{cups}}'**
  String unitCup(int count);

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{piece} other{pieces}}'**
  String unitPiece(int count);

  /// No description provided for @unitClove.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{clove} other{cloves}}'**
  String unitClove(int count);

  /// No description provided for @unitSlice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{slice} other{slices}}'**
  String unitSlice(int count);

  /// No description provided for @unitCan.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{can} other{cans}}'**
  String unitCan(int count);

  /// No description provided for @unitBunch.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{bunch} other{bunches}}'**
  String unitBunch(int count);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @favourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get favourite;

  /// No description provided for @addFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get addFavourite;

  /// No description provided for @removeFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFavourite;

  /// No description provided for @recipeGone.
  ///
  /// In en, this message translates to:
  /// **'This recipe no longer exists.'**
  String get recipeGone;

  /// No description provided for @portions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portion} other{{amount} portions}}'**
  String portions(int count, String amount);

  /// No description provided for @fewerPortions.
  ///
  /// In en, this message translates to:
  /// **'Fewer portions'**
  String get fewerPortions;

  /// No description provided for @morePortions.
  ///
  /// In en, this message translates to:
  /// **'More portions'**
  String get morePortions;

  /// No description provided for @prepTime.
  ///
  /// In en, this message translates to:
  /// **'Preparing {minutes} min'**
  String prepTime(int minutes);

  /// No description provided for @cookTime.
  ///
  /// In en, this message translates to:
  /// **'Cooking {minutes} min'**
  String cookTime(int minutes);

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @preparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get preparation;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @stepNumber.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String stepNumber(int number);

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source: {site}'**
  String source(String site);

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @copyOf.
  ///
  /// In en, this message translates to:
  /// **'{title} (copy)'**
  String copyOf(String title);

  /// No description provided for @duplicated.
  ///
  /// In en, this message translates to:
  /// **'Recipe duplicated.'**
  String get duplicated;

  /// No description provided for @deleteRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this recipe?'**
  String get deleteRecipeTitle;

  /// No description provided for @deleteRecipeMessage.
  ///
  /// In en, this message translates to:
  /// **'The recipe, its photos and its cooking history will be deleted. This cannot be undone.'**
  String get deleteRecipeMessage;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Recipe deleted.'**
  String get deleted;

  /// No description provided for @draftHint.
  ///
  /// In en, this message translates to:
  /// **'This recipe is still a draft. Add a title and at least one step with an instruction to cook it.'**
  String get draftHint;

  /// No description provided for @newRecipe.
  ///
  /// In en, this message translates to:
  /// **'New recipe'**
  String get newRecipe;

  /// No description provided for @editRecipe.
  ///
  /// In en, this message translates to:
  /// **'Edit recipe'**
  String get editRecipe;

  /// No description provided for @textLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language of the text'**
  String get textLanguage;

  /// No description provided for @restoredDraft.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes are back.'**
  String get restoredDraft;

  /// No description provided for @basics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get basics;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the recipe a title.'**
  String get titleRequired;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @servings.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get servings;

  /// No description provided for @prepMinutes.
  ///
  /// In en, this message translates to:
  /// **'Preparing (min)'**
  String get prepMinutes;

  /// No description provided for @cookMinutes.
  ///
  /// In en, this message translates to:
  /// **'Cooking (min)'**
  String get cookMinutes;

  /// No description provided for @sourceUrl.
  ///
  /// In en, this message translates to:
  /// **'Web address of the source'**
  String get sourceUrl;

  /// No description provided for @invalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter an address that starts with https://'**
  String get invalidUrl;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above zero.'**
  String get invalidNumber;

  /// No description provided for @unsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your changes?'**
  String get unsavedTitle;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'The recipe could not be saved. Your changes are still here.'**
  String get saveFailed;

  /// No description provided for @addIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get addIngredient;

  /// No description provided for @editIngredient.
  ///
  /// In en, this message translates to:
  /// **'Edit ingredient'**
  String get editIngredient;

  /// No description provided for @ingredientName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get ingredientName;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'2, 1/2 or a pinch'**
  String get amountHint;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @noUnit.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noUnit;

  /// No description provided for @optionalIngredient.
  ///
  /// In en, this message translates to:
  /// **'Optional ingredient'**
  String get optionalIngredient;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @aisle.
  ///
  /// In en, this message translates to:
  /// **'Section in the shop'**
  String get aisle;

  /// No description provided for @automaticChoice.
  ///
  /// In en, this message translates to:
  /// **'Automatic: {name}'**
  String automaticChoice(String name);

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the ingredient a name.'**
  String get nameRequired;

  /// No description provided for @addPrep.
  ///
  /// In en, this message translates to:
  /// **'Add preparation'**
  String get addPrep;

  /// No description provided for @editPrep.
  ///
  /// In en, this message translates to:
  /// **'Edit preparation'**
  String get editPrep;

  /// No description provided for @prepText.
  ///
  /// In en, this message translates to:
  /// **'What to do before cooking'**
  String get prepText;

  /// No description provided for @textRequired.
  ///
  /// In en, this message translates to:
  /// **'Write what to do.'**
  String get textRequired;

  /// No description provided for @addStep.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get addStep;

  /// No description provided for @editStep.
  ///
  /// In en, this message translates to:
  /// **'Edit step'**
  String get editStep;

  /// No description provided for @stepTitle.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get stepTitle;

  /// No description provided for @instruction.
  ///
  /// In en, this message translates to:
  /// **'Instruction'**
  String get instruction;

  /// No description provided for @timerMinutes.
  ///
  /// In en, this message translates to:
  /// **'Timer in minutes (optional)'**
  String get timerMinutes;

  /// No description provided for @usedIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients in this step'**
  String get usedIngredients;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer {minutes} min'**
  String timer(String minutes);

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get reorder;

  /// No description provided for @startCooking.
  ///
  /// In en, this message translates to:
  /// **'Start cooking'**
  String get startCooking;

  /// No description provided for @resumeCooking.
  ///
  /// In en, this message translates to:
  /// **'Resume cooking'**
  String get resumeCooking;

  /// No description provided for @continueCooking.
  ///
  /// In en, this message translates to:
  /// **'Continue cooking'**
  String get continueCooking;

  /// No description provided for @sessionProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String sessionProgress(int step, int total);

  /// No description provided for @sessionPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get sessionPreparing;

  /// No description provided for @otherSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop the other recipe?'**
  String get otherSessionTitle;

  /// No description provided for @otherSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'You are still cooking {title}. Starting this recipe stops it and its timers.'**
  String otherSessionMessage(String title);

  /// No description provided for @stopAndStart.
  ///
  /// In en, this message translates to:
  /// **'Stop it and start'**
  String get stopAndStart;

  /// No description provided for @readyCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} ready'**
  String readyCount(int done, int total);

  /// No description provided for @checkIngredients.
  ///
  /// In en, this message translates to:
  /// **'Get the ingredients ready'**
  String get checkIngredients;

  /// No description provided for @startSteps.
  ///
  /// In en, this message translates to:
  /// **'Start with step 1'**
  String get startSteps;

  /// No description provided for @previousStep.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousStep;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get nextStep;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @backToPreparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get backToPreparation;

  /// No description provided for @stopCooking.
  ///
  /// In en, this message translates to:
  /// **'Stop cooking'**
  String get stopCooking;

  /// No description provided for @stopCookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop cooking?'**
  String get stopCookingTitle;

  /// No description provided for @stopCookingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your progress and timers for this recipe will be removed.'**
  String get stopCookingMessage;

  /// No description provided for @startTimer.
  ///
  /// In en, this message translates to:
  /// **'Start timer · {time}'**
  String startTimer(String time);

  /// No description provided for @addTimer.
  ///
  /// In en, this message translates to:
  /// **'Add timer'**
  String get addTimer;

  /// No description provided for @timerName.
  ///
  /// In en, this message translates to:
  /// **'Name of the timer'**
  String get timerName;

  /// No description provided for @timerLength.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get timerLength;

  /// No description provided for @timers.
  ///
  /// In en, this message translates to:
  /// **'Timers'**
  String get timers;

  /// No description provided for @pauseTimer.
  ///
  /// In en, this message translates to:
  /// **'Pause {name}'**
  String pauseTimer(String name);

  /// No description provided for @resumeTimer.
  ///
  /// In en, this message translates to:
  /// **'Resume {name}'**
  String resumeTimer(String name);

  /// No description provided for @removeTimer.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeTimer(String name);

  /// No description provided for @timerPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timerPaused;

  /// No description provided for @timerDone.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get timerDone;

  /// No description provided for @timerOverdue.
  ///
  /// In en, this message translates to:
  /// **'{time} ago'**
  String timerOverdue(String time);

  /// No description provided for @timerFinished.
  ///
  /// In en, this message translates to:
  /// **'{name}: time is up'**
  String timerFinished(String name);

  /// No description provided for @stopSound.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get stopSound;

  /// No description provided for @timerChannel.
  ///
  /// In en, this message translates to:
  /// **'Cooking timers'**
  String get timerChannel;

  /// No description provided for @timerChannelInfo.
  ///
  /// In en, this message translates to:
  /// **'Tells you when a cooking timer is finished.'**
  String get timerChannelInfo;

  /// No description provided for @timerNotice.
  ///
  /// In en, this message translates to:
  /// **'The timer for {recipe} is finished.'**
  String timerNotice(String recipe);

  /// No description provided for @exactTitle.
  ///
  /// In en, this message translates to:
  /// **'Let timers ring on time?'**
  String get exactTitle;

  /// No description provided for @exactMessage.
  ///
  /// In en, this message translates to:
  /// **'Android may delay timers by several minutes when the app is closed. Allow \"Alarms & reminders\" for Recipe Flow to have them ring on time. Timers always ring on time while the app is open.'**
  String get exactMessage;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'Without notifications, timers only ring while the app is open.'**
  String get noNotifications;

  /// No description provided for @finishTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your meal!'**
  String get finishTitle;

  /// No description provided for @finishMessage.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get finishMessage;

  /// No description provided for @finishTimers.
  ///
  /// In en, this message translates to:
  /// **'Finishing also stops the timers that are still running.'**
  String get finishTimers;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @stars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String stars(int count);

  /// No description provided for @cookingNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for next time'**
  String get cookingNotes;

  /// No description provided for @saveAndClose.
  ///
  /// In en, this message translates to:
  /// **'Save and close'**
  String get saveAndClose;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'Cooked before'**
  String get history;

  /// No description provided for @noSession.
  ///
  /// In en, this message translates to:
  /// **'You are not cooking anything right now.'**
  String get noSession;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @fileMissing.
  ///
  /// In en, this message translates to:
  /// **'This file is missing or cannot be shown.'**
  String get fileMissing;

  /// No description provided for @media.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos'**
  String get media;

  /// No description provided for @addMedia.
  ///
  /// In en, this message translates to:
  /// **'Add photo, video or link'**
  String get addMedia;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get choosePhoto;

  /// No description provided for @recordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record a video'**
  String get recordVideo;

  /// No description provided for @chooseVideo.
  ///
  /// In en, this message translates to:
  /// **'Choose a video'**
  String get chooseVideo;

  /// No description provided for @addLink.
  ///
  /// In en, this message translates to:
  /// **'Add a link'**
  String get addLink;

  /// No description provided for @largeVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Add this large video?'**
  String get largeVideoTitle;

  /// No description provided for @largeVideoMessage.
  ///
  /// In en, this message translates to:
  /// **'It takes up {size} MB and also makes backups larger.'**
  String largeVideoMessage(int size);

  /// No description provided for @mediaFailed.
  ///
  /// In en, this message translates to:
  /// **'This file could not be added. Check that your phone has enough free space.'**
  String get mediaFailed;

  /// No description provided for @coverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Cover photo'**
  String get coverPhoto;

  /// No description provided for @useAsCover.
  ///
  /// In en, this message translates to:
  /// **'Use as cover photo'**
  String get useAsCover;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'No app could open this link.'**
  String get linkFailed;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItem;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemName;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automatic;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @removeTicked.
  ///
  /// In en, this message translates to:
  /// **'Remove ticked items'**
  String get removeTicked;

  /// No description provided for @clearList.
  ///
  /// In en, this message translates to:
  /// **'Clear the list'**
  String get clearList;

  /// No description provided for @clearListTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the list?'**
  String get clearListTitle;

  /// No description provided for @clearListMessage.
  ///
  /// In en, this message translates to:
  /// **'All items will be removed from the shopping list.'**
  String get clearListMessage;

  /// No description provided for @inTheBasket.
  ///
  /// In en, this message translates to:
  /// **'In the basket'**
  String get inTheBasket;

  /// No description provided for @actionsFor.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String actionsFor(String name);

  /// No description provided for @addToList.
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get addToList;

  /// No description provided for @addToListHint.
  ///
  /// In en, this message translates to:
  /// **'Untick what you already have at home.'**
  String get addToListHint;

  /// No description provided for @addCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item} other{Add {count} items}}'**
  String addCount(int count);

  /// No description provided for @addedToList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item added to the shopping list.} other{{count} items added to the shopping list.}}'**
  String addedToList(int count);

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupMake.
  ///
  /// In en, this message translates to:
  /// **'Make a backup'**
  String get backupMake;

  /// No description provided for @backupHint.
  ///
  /// In en, this message translates to:
  /// **'Saves everything in one file. Keep it somewhere other than this phone.'**
  String get backupHint;

  /// No description provided for @backupWarning.
  ///
  /// In en, this message translates to:
  /// **'The file contains all your recipes, photos and videos, and is not protected by a password. Videos may show where they were recorded.'**
  String get backupWarning;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @backupBusy.
  ///
  /// In en, this message translates to:
  /// **'Making the backup…'**
  String get backupBusy;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupDone;

  /// No description provided for @backupDoneMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Backup saved. 1 photo or video was missing and is not in it.} other{Backup saved. {count} photos or videos were missing and are not in it.}}'**
  String backupDoneMissing(int count);

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved. Check that there is enough free space.'**
  String get backupFailed;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restore;

  /// No description provided for @restoreChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the backup…'**
  String get restoreChecking;

  /// No description provided for @restoreInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is damaged or is not a Recipe Flow backup. Nothing was changed.'**
  String get restoreInvalid;

  /// No description provided for @restoreNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of Recipe Flow. Update the app first.'**
  String get restoreNewer;

  /// No description provided for @restoreNoSpace.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be read. Check that there is enough free space.'**
  String get restoreNoSpace;

  /// No description provided for @restoreBusy.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoreBusy;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restoring failed. Nothing was changed.'**
  String get restoreFailed;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'The backup has been restored.'**
  String get restoreDone;

  /// No description provided for @backupFrom.
  ///
  /// In en, this message translates to:
  /// **'Backup of {date}'**
  String backupFrom(String date);

  /// No description provided for @recipeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe} other{{count} recipes}}'**
  String recipeCount(int count);

  /// No description provided for @mediaCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo or video} other{{count} photos and videos}}'**
  String mediaCount(int count);

  /// No description provided for @missingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo or video was missing when it was made} other{{count} photos or videos were missing when it was made}}'**
  String missingCount(int count);

  /// No description provided for @restoreHow.
  ///
  /// In en, this message translates to:
  /// **'How to restore'**
  String get restoreHow;

  /// No description provided for @mergeOption.
  ///
  /// In en, this message translates to:
  /// **'Add to my recipes'**
  String get mergeOption;

  /// No description provided for @mergeHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps what is on this phone and adds what is missing.'**
  String get mergeHint;

  /// No description provided for @replaceOption.
  ///
  /// In en, this message translates to:
  /// **'Replace everything'**
  String get replaceOption;

  /// No description provided for @replaceHint.
  ///
  /// In en, this message translates to:
  /// **'Deletes what is on this phone and puts the backup in its place.'**
  String get replaceHint;

  /// No description provided for @replaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace everything?'**
  String get replaceTitle;

  /// No description provided for @replaceMessage.
  ///
  /// In en, this message translates to:
  /// **'All recipes, photos, videos, cooking history and the shopping list on this phone are deleted. This cannot be undone.'**
  String get replaceMessage;

  /// No description provided for @replaceAll.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceAll;

  /// No description provided for @conflicts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe is different in the backup} other{{count} recipes are different in the backup}}'**
  String conflicts(int count);

  /// No description provided for @keepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep the one on this phone'**
  String get keepMine;

  /// No description provided for @useBackup.
  ///
  /// In en, this message translates to:
  /// **'Use the one from the backup'**
  String get useBackup;

  /// No description provided for @keepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get keepBoth;

  /// No description provided for @importOption.
  ///
  /// In en, this message translates to:
  /// **'Import from text, photo or subtitles'**
  String get importOption;

  /// No description provided for @importRecipe.
  ///
  /// In en, this message translates to:
  /// **'Import a recipe'**
  String get importRecipe;

  /// No description provided for @importIntro.
  ///
  /// In en, this message translates to:
  /// **'Paste a recipe or a transcript, or take a photo of a recipe. This phone reads it; nothing is sent anywhere. You check everything before it is saved.'**
  String get importIntro;

  /// No description provided for @chooseSubtitles.
  ///
  /// In en, this message translates to:
  /// **'Choose subtitles'**
  String get chooseSubtitles;

  /// No description provided for @recipeText.
  ///
  /// In en, this message translates to:
  /// **'Recipe or transcript'**
  String get recipeText;

  /// No description provided for @creator.
  ///
  /// In en, this message translates to:
  /// **'Made by (optional)'**
  String get creator;

  /// No description provided for @youtubeHint.
  ///
  /// In en, this message translates to:
  /// **'The app does not open the video itself. An AI app that can watch YouTube, such as Gemini, can write down the recipe: share the question below, copy the whole answer and choose Paste here. You can also paste the transcript of the video.'**
  String get youtubeHint;

  /// No description provided for @importContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue and check'**
  String get importContinue;

  /// No description provided for @readingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Reading the photo…'**
  String get readingPhoto;

  /// No description provided for @aiWorking.
  ///
  /// In en, this message translates to:
  /// **'The AI on this phone is sorting the recipe. This can take a minute.'**
  String get aiWorking;

  /// No description provided for @oneMoment.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get oneMoment;

  /// No description provided for @photoNotRead.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be read. Type or paste the text instead.'**
  String get photoNotRead;

  /// No description provided for @noTextInPhoto.
  ///
  /// In en, this message translates to:
  /// **'No text was found in the photo. Try again with more light, from straight above.'**
  String get noTextInPhoto;

  /// No description provided for @notATextFile.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be read as text.'**
  String get notATextFile;

  /// No description provided for @nothingToImport.
  ///
  /// In en, this message translates to:
  /// **'Add a text or a link first.'**
  String get nothingToImport;

  /// No description provided for @tooLongForAi.
  ///
  /// In en, this message translates to:
  /// **'This text is too long for the AI on this phone, so the app read it without AI.'**
  String get tooLongForAi;

  /// No description provided for @aiFailed.
  ///
  /// In en, this message translates to:
  /// **'The AI could not read this, so the app read it without AI.'**
  String get aiFailed;

  /// No description provided for @chooseRecipe.
  ///
  /// In en, this message translates to:
  /// **'Which recipe?'**
  String get chooseRecipe;

  /// No description provided for @stopImport.
  ///
  /// In en, this message translates to:
  /// **'Stop importing?'**
  String get stopImport;

  /// No description provided for @stopImportMessage.
  ///
  /// In en, this message translates to:
  /// **'The text on this page is not kept.'**
  String get stopImportMessage;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI on this phone'**
  String get aiTitle;

  /// No description provided for @aiUse.
  ///
  /// In en, this message translates to:
  /// **'Use the AI on this phone'**
  String get aiUse;

  /// No description provided for @aiUseHint.
  ///
  /// In en, this message translates to:
  /// **'Works without internet. Can make mistakes.'**
  String get aiUseHint;

  /// No description provided for @aiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available on this phone. The app recognises headings, amounts and numbered steps instead.'**
  String get aiUnavailable;

  /// No description provided for @aiDownloadable.
  ///
  /// In en, this message translates to:
  /// **'Available after a download by Android.'**
  String get aiDownloadable;

  /// No description provided for @aiDownloading.
  ///
  /// In en, this message translates to:
  /// **'Android is downloading the model…'**
  String get aiDownloading;

  /// No description provided for @aiAvailable.
  ///
  /// In en, this message translates to:
  /// **'Ready to use. Works without internet.'**
  String get aiAvailable;

  /// No description provided for @aiDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download the AI model?'**
  String get aiDownloadTitle;

  /// No description provided for @aiDownloadMessage.
  ///
  /// In en, this message translates to:
  /// **'Android downloads the model from Google. It can be large, so use Wi-Fi. After that it works without internet, and your recipes stay on this phone.'**
  String get aiDownloadMessage;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @importPrivacy.
  ///
  /// In en, this message translates to:
  /// **'You can import text, photos and subtitles (SRT or VTT). They are read on this phone, and the app keeps no copy of the original. The app has no access to the internet.'**
  String get importPrivacy;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the imported recipe'**
  String get reviewTitle;

  /// No description provided for @reviewMessage.
  ///
  /// In en, this message translates to:
  /// **'Compare amounts, times and temperatures with the original. Nothing is saved to your recipes until you choose Save.'**
  String get reviewMessage;

  /// No description provided for @titleUnknown.
  ///
  /// In en, this message translates to:
  /// **'No title found'**
  String get titleUnknown;

  /// No description provided for @servingsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Number of portions unknown'**
  String get servingsUnknown;

  /// No description provided for @timesUnknown.
  ///
  /// In en, this message translates to:
  /// **'Preparation and cooking time unknown'**
  String get timesUnknown;

  /// No description provided for @ingredientsUnknown.
  ///
  /// In en, this message translates to:
  /// **'No ingredients found'**
  String get ingredientsUnknown;

  /// No description provided for @stepsUnknown.
  ///
  /// In en, this message translates to:
  /// **'No steps found'**
  String get stepsUnknown;

  /// No description provided for @showSource.
  ///
  /// In en, this message translates to:
  /// **'Show the original text'**
  String get showSource;

  /// No description provided for @recipeNumber.
  ///
  /// In en, this message translates to:
  /// **'Recipe {number}'**
  String recipeNumber(int number);

  /// No description provided for @amountsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Amount unknown: {names}'**
  String amountsUnknown(String names);

  /// No description provided for @stepsDoubtful.
  ///
  /// In en, this message translates to:
  /// **'These steps mention a number that is not in the text: {steps}'**
  String stepsDoubtful(String steps);

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @askAi.
  ///
  /// In en, this message translates to:
  /// **'Ask an AI for a recipe'**
  String get askAi;

  /// No description provided for @askAiIntro.
  ///
  /// In en, this message translates to:
  /// **'Use any AI app you like, such as ChatGPT or Gemini:\n1. Describe what you want below, or put a recipe there.\n2. Copy the question and paste it in the AI app.\n3. Copy the whole answer, come back here and choose Paste.'**
  String get askAiIntro;

  /// No description provided for @askAiRequest.
  ///
  /// In en, this message translates to:
  /// **'What do you want to cook?'**
  String get askAiRequest;

  /// No description provided for @askAiHint.
  ///
  /// In en, this message translates to:
  /// **'For example: a quick vegetarian pasta for 2, without mushrooms'**
  String get askAiHint;

  /// No description provided for @askAiPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Recipe Flow sends nothing. The AI app sees what you paste there.'**
  String get askAiPrivacy;

  /// No description provided for @askAiEmpty.
  ///
  /// In en, this message translates to:
  /// **'Describe the recipe first.'**
  String get askAiEmpty;

  /// No description provided for @askAiCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy question'**
  String get askAiCopy;

  /// No description provided for @askAiNext.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it in your AI app, then paste the answer here.'**
  String get askAiNext;

  /// No description provided for @nothingCopied.
  ///
  /// In en, this message translates to:
  /// **'There is no copied text to paste.'**
  String get nothingCopied;

  /// No description provided for @chatAnswerIncomplete.
  ///
  /// In en, this message translates to:
  /// **'This answer is not complete. Copy the whole answer, or ask the AI to give it again.'**
  String get chatAnswerIncomplete;

  /// No description provided for @reviewChatAi.
  ///
  /// In en, this message translates to:
  /// **'An AI wrote this recipe and can make mistakes. Check amounts, times, temperatures and allergens. Nothing is saved to your recipes until you choose Save.'**
  String get reviewChatAi;

  /// No description provided for @askAboutVideo.
  ///
  /// In en, this message translates to:
  /// **'Ask an AI about this video'**
  String get askAboutVideo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'nl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'nl':
      return AppLocalizationsNl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
