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
  /// **'Source'**
  String get source;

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
