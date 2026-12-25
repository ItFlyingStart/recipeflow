import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';
import 'package:recipeflow/domain/shopping.dart';

import '../support.dart';

ShoppingItem _item(
  String name, [
  double? quantity,
  Unit? unit,
  String freeText = '',
]) => ShoppingItem(
  name: name,
  quantity: quantity,
  unit: unit,
  freeText: freeText,
);

void main() {
  test('adds only amounts of the same kind', () {
    for (final (a, unitA, b, unitB, sum) in [
      (200.0, Unit.g, 1.0, Unit.kg, (1.2, Unit.kg)),
      (200.0, Unit.g, 300.0, Unit.g, (500.0, Unit.g)),
      (500.0, Unit.ml, 0.5, Unit.l, (1.0, Unit.l)),
      (1.0, Unit.tsp, 1.0, Unit.tsp, (2.0, Unit.tsp)),
      (1.0, Unit.tbsp, 3.0, Unit.tsp, (2.0, Unit.tbsp)),
      (2.0, null, 1.0, Unit.piece, (3.0, Unit.piece)),
      (2.0, Unit.can, 1.0, Unit.can, (3.0, Unit.can)),
      (100.0, Unit.g, 1.0, Unit.cup, null),
      (100.0, Unit.g, 100.0, Unit.ml, null),
      (1.0, null, 1.0, Unit.clove, null),
    ]) {
      expect(addAmounts(a, unitA, b, unitB), sum, reason: '$unitA $unitB');
    }
  });

  test('merges by name, whatever the capitals and spaces', () {
    final list = [
      _item('Tomatoes', 400, Unit.g),
      _item('Salt', null, null, 'a pinch'),
    ];
    final changes = mergeItems(list, [
      _item('tomatoes ', 700, Unit.g),
      _item('Salt', null, null, 'a pinch'),
      _item('Salt', 5, Unit.g),
      _item('Onion', 1),
      _item('onion', 2),
    ]);
    expect(
      [for (final i in changes) (i.name, i.quantity, i.unit)],
      [('Tomatoes', 1.1, Unit.kg), ('Salt', 5.0, Unit.g), ('Onion', 3.0, null)],
    );
    expect(changes.first.id, list.first.id);
  });

  test('leaves ticked and changed items alone', () {
    final list = [
      ShoppingItem(name: 'Milk', quantity: 1, unit: Unit.l, checked: true),
      ShoppingItem(name: 'Eggs', quantity: 6, edited: true),
    ];
    final changes = mergeItems(list, [
      _item('Milk', 1, Unit.l),
      _item('Eggs', 2),
    ]);
    expect(changes, hasLength(2));
    expect(list.map((i) => i.id), isNot(contains(changes.first.id)));
  });

  test('scales ingredients and finds their section', () {
    final recipe = fullRecipe();
    final items = itemsFor(recipe, recipe.ingredients, 'nl', portions: 3);
    expect(
      [for (final i in items) (i.name, i.quantity, i.freeText, i.aisle)],
      [
        ('Tomaten', 600.0, '', Aisle.produce),
        ('Zout', null, 'een snufje', Aisle.spices),
      ],
    );
  });

  test('survives a round trip through JSON', () {
    final item = ShoppingItem(
      name: 'Milk',
      quantity: 1.5,
      unit: Unit.l,
      aisle: Aisle.dairyAndEggs,
      checked: true,
      edited: true,
      recipeId: newId(),
    );
    expect(ShoppingItem.fromJson(item.toJson()).toJson(), item.toJson());
    expect(
      () => ShoppingItem.fromJson({...item.toJson(), 'quantity': -1}),
      throwsFormatException,
    );
  });
}
