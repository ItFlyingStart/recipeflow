import '../quantity.dart';
import '../recipe.dart';
import '../recipe_types.dart';

const _units = {
  Unit.g: 'g gr gram grams',
  Unit.kg: 'kg kilo kilos kilogram',
  Unit.ml: 'ml milliliter milliliters millilitre millilitres',
  Unit.l: 'l liter liters litre litres',
  Unit.tsp: 'tsp tsps teaspoon teaspoons tl theelepel theelepels theelepeltje',
  Unit.tbsp: 'tbsp tbsps tbs tablespoon tablespoons el eetlepel eetlepels',
  Unit.cup: 'cup cups kop koppen kopje kopjes',
  Unit.piece: 'piece pieces pcs stuk stuks',
  Unit.clove: 'clove cloves teen tenen teentje teentjes',
  Unit.slice: 'slice slices plak plakken plakje plakjes snee sneetje sneetjes',
  Unit.can: 'can cans tin tins blik blikken blikje blikjes',
  Unit.bunch: 'bunch bunches bos bosje bosjes',
};

final _unitOf = {
  for (final MapEntry(key: unit, value: words) in _units.entries)
    for (final word in words.split(' ')) word: unit,
};

/// Units that the app does not have. The amount then stays as words, because
/// converting is not the app's decision.
const _otherUnits =
    r'(?:oz|ounces?|lbs?|pounds?|ons|pond|pints?|quarts?|sticks?|inch|cm)\b';

const _number =
    r'(?:\d+\s+\d+\s*/\s*\d+|\d+\s*/\s*\d+|\d+(?:[.,]\d+)?\s*[½⅓⅔¼¾⅛]?|[½⅓⅔¼¾⅛])';

final _amount = RegExp(
  '^(?:(?:ca\\.?|circa|about|approx\\.?|ongeveer|±)\\s*)?($_number)'
  '(?:\\s*(?:-|–|to|tot|à|or|of|x|×)\\s*($_number))?(?![\\d/])',
  caseSensitive: false,
);

final _vague = RegExp(
  r'^((?:een |a |an )?(?:flinke |kleine |good |small |large )?'
  r'(?:snuf(?:je)?|pinch|scheut(?:je)?|splash|hand(?:je)?vol|handful|beetje|'
  r'little|drizzle|klontje|knob|dash|mespuntje))\b\s*(?:of |van )?',
  caseSensitive: false,
);

final _toTaste = RegExp(
  r',?\s*\(?\b(to taste|naar smaak)\b\)?',
  caseSensitive: false,
);

final _optional = RegExp(
  r',?\s*\(?\b(optional|optioneel|naar keuze)\b\)?',
  caseSensitive: false,
);

/// Whether [line] starts with an amount, and so may be an ingredient.
bool startsWithAmount(String line) {
  final text = cleanLine(line);
  return _amount.hasMatch(text) || _vague.hasMatch(text);
}

/// Without the bullet or check box in front of it.
String cleanLine(String line) => line
    .replaceFirst(RegExp(r'^[\s•\-–—*▢□☐☑✓✔·●○▪]+'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Reads a line such as "2 el olijfolie" or "200 g tomatoes, chopped". What it
/// does not recognise stays in the name; an amount is never made up.
Ingredient? parseIngredient(String line, String language) {
  var text = cleanLine(line);
  if (text.isEmpty) return null;
  final result = Ingredient();
  String take(RegExp pattern) {
    final match = pattern.firstMatch(text);
    if (match == null) return '';
    text = text.replaceRange(match.start, match.end, '').trim();
    return match[1]!;
  }

  result.optional = take(_optional).isNotEmpty;
  final amount = _amount.firstMatch(text);
  if (amount != null) {
    var rest = text.substring(amount.end).trimLeft();
    final word = RegExp(r'^([a-zA-Z]+)\.?(?=\s|$|,)').firstMatch(rest);
    final name = word?[1]!.toLowerCase();
    final other = RegExp(_otherUnits, caseSensitive: false).matchAsPrefix(rest);
    var unit = _unitOf[name];
    var factor = 1.0;
    if (name == 'dl' || name == 'cl') {
      unit = Unit.ml;
      factor = name == 'dl' ? 100 : 10;
    }
    final after = other?.end ?? (unit == null ? 0 : word!.end);
    rest = rest.substring(after).trimLeft();
    if (rest.isNotEmpty || unit != null) {
      final quantity = readNumber(amount[1]!);
      if (amount[2] != null || other != null || quantity == null) {
        result.freeText[language] = text
            .substring(0, text.length - rest.length)
            .trim();
      } else {
        result
          ..quantity = quantity * factor
          ..unit = unit;
      }
      text = rest;
    }
  } else {
    final vague = take(_vague);
    result.freeText[language] = vague.isEmpty ? take(_toTaste) : vague;
  }
  text = text.replaceFirst(
    RegExp('^(?:of|van|de|het|the) ', caseSensitive: false),
    '',
  );
  // "tomatoes (ripe), chopped"
  final notes = <String>[];
  text = text.replaceAllMapped(RegExp(r'\s*\(([^)]*)\)'), (m) {
    notes.add(m[1]!.trim());
    return '';
  });
  final comma = text.indexOf(', ');
  if (comma > 0) {
    notes.add(text.substring(comma + 2).trim());
    text = text.substring(0, comma);
  }
  notes.removeWhere((n) => n.isEmpty);
  if (notes.isNotEmpty) result.notes = notes.join(', ');
  text = text.replaceFirst(RegExp(r'[\s.,;:]+$'), '').trim();
  if (text.isEmpty) return null;
  result.name[language] = text;
  return result;
}

/// Like [parseQuantity], but reads "1.500" the way recipes mean it.
double? readNumber(String text) => parseQuantity(
  RegExp(r'^\d{1,3}[.,]\d{3}$').hasMatch(text.trim())
      ? text.replaceAll(RegExp('[.,]'), '')
      : text,
);
