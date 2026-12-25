import 'aisles.dart';
import 'quantity.dart';
import 'recipe.dart';
import 'recipe_types.dart';

class ShoppingItem {
  ShoppingItem({
    String? id,
    required this.name,
    this.quantity,
    this.unit,
    this.freeText = '',
    this.aisle = Aisle.other,
    this.checked = false,
    this.edited = false,
    this.recipeId,
  }) : id = id ?? newId();

  factory ShoppingItem.fromJson(Map<String, Object?> json) {
    final quantity = (json['quantity'] as num?)?.toDouble();
    if (quantity != null && !(quantity > 0 && quantity.isFinite)) {
      throw const FormatException('Invalid quantity');
    }
    return ShoppingItem(
      id: json['id']! as String,
      name: json['name']! as String,
      quantity: quantity,
      unit: switch (json['unit']) {
        null => null,
        final name => Unit.values.byName(name as String),
      },
      freeText: json['freeText'] as String? ?? '',
      aisle: Aisle.values.byName(json['aisle']! as String),
      checked: json['checked'] as bool? ?? false,
      edited: json['edited'] as bool? ?? false,
      recipeId: json['recipeId'] as String?,
    );
  }

  final String id;
  final String name;
  final double? quantity;
  final Unit? unit;

  /// An amount in words, such as "a pinch".
  final String freeText;
  final Aisle aisle;
  final bool checked;

  /// Changed by hand, so adding recipes leaves it alone.
  final bool edited;
  final String? recipeId;

  ShoppingItem withAmount(double quantity, Unit? unit) => ShoppingItem(
    id: id,
    name: name,
    quantity: quantity,
    unit: unit,
    aisle: aisle,
    recipeId: recipeId,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'quantity': ?quantity,
    'unit': ?unit?.name,
    if (freeText.isNotEmpty) 'freeText': freeText,
    'aisle': aisle.name,
    if (checked) 'checked': true,
    if (edited) 'edited': true,
    'recipeId': ?recipeId,
  };
}

/// The smallest unit of the same kind, and how many of those [unit] holds.
/// Only units that convert exactly belong together: grams and cups do not.
(Unit?, double) _base(Unit? unit) => switch (unit) {
  Unit.kg => (Unit.g, 1000),
  Unit.l => (Unit.ml, 1000),
  Unit.tbsp => (Unit.tsp, 3),
  null => (Unit.piece, 1),
  _ => (unit, 1),
};

String _key(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// The sum of two amounts, or null when they are of different kinds.
(double, Unit?)? addAmounts(double a, Unit? unitA, double b, Unit? unitB) {
  if (unitA == unitB) return _tidy(a + b, unitA);
  final (baseA, sizeA) = _base(unitA);
  final (baseB, sizeB) = _base(unitB);
  if (baseA != baseB) return null;
  return _tidy(a * sizeA + b * sizeB, baseA);
}

/// Prefers the unit people would use: 1.2 kg over 1200 g.
(double, Unit?) _tidy(double quantity, Unit? unit) => switch (unit) {
  Unit.g when quantity >= 1000 => (quantity / 1000, Unit.kg),
  Unit.ml when quantity >= 1000 => (quantity / 1000, Unit.l),
  Unit.tsp when quantity >= 3 => (quantity / 3, Unit.tbsp),
  _ => (quantity, unit),
};

/// What has to change in [list] to add [added]: new items, and items with a
/// higher amount. Items that were ticked or changed by hand stay as they are.
List<ShoppingItem> mergeItems(
  List<ShoppingItem> list,
  List<ShoppingItem> added,
) {
  final result = [...list];
  final changed = <String>{};
  for (final item in added) {
    final (index, merged) = _merge(result, item);
    if (merged == null) continue;
    index == null ? result.add(merged) : result[index] = merged;
    changed.add(merged.id);
  }
  return result.where((item) => changed.contains(item.id)).toList();
}

/// Where [item] goes and what it becomes; no item when the list has it.
(int?, ShoppingItem?) _merge(List<ShoppingItem> list, ShoppingItem item) {
  for (final (index, old) in list.indexed) {
    if (old.checked || old.edited || _key(old.name) != _key(item.name)) {
      continue;
    }
    final (a, b) = (old.quantity, item.quantity);
    if (a == null && b == null && _key(old.freeText) == _key(item.freeText)) {
      return (null, null);
    }
    if (a == null || b == null) continue;
    if (addAmounts(a, old.unit, b, item.unit) case (final sum, final unit)?) {
      return (index, old.withAmount(sum, unit));
    }
  }
  return (null, item);
}

/// The shopping items for [ingredients] of [recipe], in [language].
List<ShoppingItem> itemsFor(
  Recipe recipe,
  Iterable<Ingredient> ingredients,
  String language, {
  double? portions,
}) => [
  for (final i in ingredients)
    ShoppingItem(
      name: i.name.resolve(language, recipe.originalLocale),
      quantity: scaleQuantity(
        i.quantity,
        base: recipe.servings,
        wanted: portions,
      ),
      unit: i.unit,
      freeText: i.quantity == null
          ? i.freeText.resolve(language, recipe.originalLocale)
          : '',
      aisle: i.aisle ?? suggestAisle(i.name),
      recipeId: recipe.id,
    ),
];
