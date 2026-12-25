import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/domain/quantity.dart';
import 'package:recipeflow/domain/recipe_types.dart';

void main() {
  test('scales by portions', () {
    expect(scaleQuantity(200, base: 2, wanted: 3), 300);
    expect(scaleQuantity(1, base: 4, wanted: 2), 0.5);
    expect(scaleQuantity(1.5, base: 2.5, wanted: 5), 3);
  });

  test('an unusable base leaves amounts alone', () {
    expect(scaleQuantity(200, base: 0, wanted: 3), 200);
    expect(scaleQuantity(200, base: -1, wanted: 3), 200);
    expect(scaleQuantity(200, wanted: 3), 200);
    expect(scaleQuantity(200, base: 2, wanted: 0), 200);
    expect(scaleQuantity(null, base: 2, wanted: 3), isNull);
  });

  test('scaling up and down again changes nothing visible', () {
    final third = scaleQuantity(1, base: 3, wanted: 1);
    expect(formatQuantity(third!, 'en'), '⅓');
    expect(scaleQuantity(third, base: 1, wanted: 3), closeTo(1, 1e-12));
  });

  test('writes amounts like a cookbook', () {
    expect(formatQuantity(1.5, 'en'), '1½');
    expect(formatQuantity(0.25, 'nl', unit: Unit.tsp), '¼');
    expect(formatQuantity(1.5, 'nl', unit: Unit.kg), '1,5');
    expect(formatQuantity(1.5, 'en', unit: Unit.kg), '1.5');
    expect(formatQuantity(333.33, 'en', unit: Unit.g), '333');
    expect(formatQuantity(2, 'en'), '2');
  });

  test('reads what people type', () {
    for (final (text, value) in [
      ('2', 2.0),
      ('1,5', 1.5),
      ('1.5', 1.5),
      ('1/2', 0.5),
      ('11/2', 5.5),
      ('1 1/2', 1.5),
      ('½', 0.5),
      ('1½', 1.5),
      (' 3 ', 3.0),
    ]) {
      expect(parseQuantity(text), value, reason: text);
    }
    for (final text in ['', '0', '-1', '1/0', 'a pinch', '2 big', '½½']) {
      expect(parseQuantity(text), isNull, reason: text);
    }
  });
}
