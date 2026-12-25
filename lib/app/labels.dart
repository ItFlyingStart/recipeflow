import 'package:flutter/widgets.dart';

import '../domain/quantity.dart';
import '../domain/recipe.dart';
import '../domain/recipe_types.dart';
import '../l10n/app_localizations.dart';

extension LabelContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// "en" or "nl".
  String get language => Localizations.localeOf(this).languageCode;
}

extension Labels on AppLocalizations {
  String categoryName(Category value) => switch (value) {
    Category.breakfast => categoryBreakfast,
    Category.lunch => categoryLunch,
    Category.dinner => categoryDinner,
    Category.soup => categorySoup,
    Category.salad => categorySalad,
    Category.side => categorySide,
    Category.dessert => categoryDessert,
    Category.baking => categoryBaking,
    Category.snack => categorySnack,
    Category.drink => categoryDrink,
  };

  String difficultyName(Difficulty value) => switch (value) {
    Difficulty.easy => difficultyEasy,
    Difficulty.medium => difficultyMedium,
    Difficulty.hard => difficultyHard,
  };

  String aisleName(Aisle value) => switch (value) {
    Aisle.produce => aisleProduce,
    Aisle.meatAndFish => aisleMeatAndFish,
    Aisle.dairyAndEggs => aisleDairyAndEggs,
    Aisle.bakery => aisleBakery,
    Aisle.pantry => aislePantry,
    Aisle.spices => aisleSpices,
    Aisle.frozen => aisleFrozen,
    Aisle.drinks => aisleDrinks,
    Aisle.other => aisleOther,
  };

  String unitName(Unit value, [double quantity = 1]) {
    final count = quantity <= 1 ? 1 : 2;
    return switch (value) {
      Unit.g || Unit.kg || Unit.ml || Unit.l => value.name,
      Unit.tsp => unitTsp,
      Unit.tbsp => unitTbsp,
      Unit.cup => unitCup(count),
      Unit.piece => unitPiece(count),
      Unit.clove => unitClove(count),
      Unit.slice => unitSlice(count),
      Unit.can => unitCan(count),
      Unit.bunch => unitBunch(count),
    };
  }

  /// "200 g", "1½ tbsp" or "a pinch"; empty when there is no amount.
  String amountOf(double? quantity, Unit? unit, String freeText) {
    if (quantity == null) return freeText;
    final number = formatQuantity(quantity, localeName, unit: unit);
    // "2 eggs" reads better than "2 pieces eggs".
    return unit == null || unit == Unit.piece
        ? number
        : '$number ${unitName(unit, quantity)}';
  }

  /// The amount of [ingredient], scaled from [base] to [wanted] portions.
  String ingredientAmount(
    Ingredient ingredient,
    String originalLocale, {
    double? base,
    double? wanted,
  }) => amountOf(
    scaleQuantity(ingredient.quantity, base: base, wanted: wanted),
    ingredient.unit,
    ingredient.freeText.resolve(localeName, originalLocale),
  );

  String portionCount(double count) =>
      portions(count == 1 ? 1 : 2, formatQuantity(count, localeName));

  String titleOf(LocalText title, String originalLocale) =>
      title.isEmpty ? untitled : title.resolve(localeName, originalLocale);
}
