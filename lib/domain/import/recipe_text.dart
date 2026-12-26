import '../library.dart';
import '../links.dart';
import '../recipe.dart';
import '../recipe_types.dart';
import 'duration_text.dart';
import 'ingredient_text.dart';
import 'transcript.dart';

/// Longer texts are cut off; no recipe comes near this.
const maxImportLength = 100000;

final _ingredientHeading = RegExp(
  r'^\W*(?:ingredi[eë]nten|ingredients|benodigdheden|dit heb je nodig|'
  r"wat heb je nodig|you(?:['’]ll| will) need|what you need)\b(.*)$",
  caseSensitive: false,
);
final _stepHeading = RegExp(
  r'^\W*(?:instructions?|method|directions|preparation|how to make(?: it)?|'
  r'steps|bereiding(?:swijze)?|werkwijze|instructies|zo maak je het|'
  r'aan de slag|stappen)\b(.*)$',
  caseSensitive: false,
);
final _otherHeading = RegExp(
  r'^\W*(?:tips?|notes?|nutrition(?:al)?|voedingswaarden?|opmerkingen|'
  r'variaties|bewaren|storage)\b(.{0,30})$',
  caseSensitive: false,
);
final _servings = [
  RegExp(
    r'\b(?:serves|servings?|makes|yields?|voor|porties|aantal personen)\b'
    r'\W{0,3}(\d{1,2})(?!\s*(?:min|uur|hour|g\b|gram|ml|°))',
    caseSensitive: false,
  ),
  RegExp(
    r'\b(\d{1,2})(?:\s*(?:-|–|to|tot)\s*\d{1,2})?\s*'
    r'(?:servings?|portions?|people|persons?|personen|porties|pers)\b',
    caseSensitive: false,
  ),
];
final _prepTime = RegExp(
  r'\b(?:prep(?:aration|ping)?(?: ?time)?|voorbereiding(?:stijd)?|'
  r'voorbereiden)\b',
  caseSensitive: false,
);
final _cookTime = RegExp(
  r'\b(?:cook(?:ing)?(?: ?time)?|bak(?:ing time|e time|tijd)|kooktijd|'
  r'oventijd|bereidingstijd|bereiding)\b',
  caseSensitive: false,
);
final _stepNumber = RegExp(
  r'^\s*(?:(?:step|stap)\s*\d{1,2}\s*[.:)\-–]?|\d{1,2}\s*[.):](?!\d))\s*',
  caseSensitive: false,
);

const _languageWords = {
  'nl': {'de', 'het', 'een', 'en', 'van', 'met', 'voor', 'tot', 'je', 'aan'},
  'en': {'the', 'a', 'and', 'of', 'with', 'for', 'until', 'to', 'your', 'on'},
};

/// The language of [text] when that is clear, else [fallback].
String detectLanguage(String text, String fallback) {
  final words = text.toLowerCase().split(RegExp(r'[^\p{L}]+', unicode: true));
  int count(String language) =>
      words.where(_languageWords[language]!.contains).length;
  final (en, nl) = (count('en'), count('nl'));
  return en == nl ? fallback : (en > nl ? 'en' : 'nl');
}

/// Reads one or more recipes from a text without any AI: it looks for headings,
/// amounts and numbered steps in English and Dutch. What it cannot find stays
/// empty, for the user to fill in.
List<Recipe> readRecipes(String text, {required String language}) {
  final lines = _cut(text)
      .replaceAll('\r\n', '\n')
      .split(RegExp('[\r\n]'))
      .map((l) => l.trimRight())
      .toList();
  final recipes = [
    for (final part in _split(lines))
      _readOne(part, detectLanguage(part.join('\n'), language)),
  ];
  return recipes;
}

String _cut(String text) =>
    text.length <= maxImportLength ? text : text.substring(0, maxImportLength);

/// Makes a first version from a spoken text. Without headings or amounts there
/// is no telling what the ingredients are, so it only divides the text into
/// steps, each linked to its moment when [videoId] is known.
Recipe readTranscript(
  List<TranscriptPart> parts, {
  required String language,
  String? videoId,
}) {
  final spoken = detectLanguage(parts.map((p) => p.text).join(' '), language);
  final recipe = Recipe(originalLocale: spoken);
  final words = StringBuffer();
  Duration? start;
  void finish() {
    if (start == null) return;
    final step = stepFromText('$words', spoken);
    recipe.steps.add(step);
    if (videoId != null) {
      recipe.media.add(
        RecipeMedia(
          kind: MediaKind.link,
          stepId: step.id,
          url: youtubeUrl(videoId, at: start),
        ),
      );
    }
    words.clear();
    start = null;
  }

  var length = 0;
  for (final part in parts) {
    if ((length += part.text.length) > maxImportLength) break;
    start ??= part.start;
    if (words.isNotEmpty) words.write(' ');
    words.write(part.text);
    final sentence = RegExp(r'[.!?]$').hasMatch(part.text);
    if (words.length >= (sentence ? 200 : 400)) finish();
  }
  finish();
  return recipe;
}

/// The heading that [line] is, with the text behind it, else null.
({bool ingredients, String rest})? _heading(String line) {
  for (final (pattern, ingredients) in [
    (_ingredientHeading, true),
    (_stepHeading, false),
  ]) {
    final rest = pattern.firstMatch(line)?[1]?.trim();
    if (rest == null) continue;
    // "Preparation: 10 minutes" is a fact, and "Method acting…" a sentence.
    if (durationsIn(rest).isNotEmpty && rest.length < 40) continue;
    if (rest.startsWith(':')) {
      return (ingredients: ingredients, rest: rest.substring(1).trim());
    }
    if (rest.isEmpty || rest.startsWith('(') || _servingsIn(rest) != null) {
      return (ingredients: ingredients, rest: '');
    }
  }
  return null;
}

double? _servingsIn(String line) {
  for (final pattern in _servings) {
    final number = double.parse(pattern.firstMatch(line)?[1] ?? '0');
    if (number > 0) return number;
  }
  return null;
}

/// Divides [lines] where a second list of ingredients follows after steps.
List<List<String>> _split(List<String> lines) {
  final starts = <int>[0];
  var seenSteps = false;
  var seenIngredients = false;
  for (final (n, line) in lines.indexed) {
    final heading = _heading(line);
    if (heading == null) continue;
    if (!heading.ingredients) {
      seenSteps = true;
    } else {
      if (seenIngredients && seenSteps) {
        // The title is the nearest line above that is not a fact.
        var title = n - 1;
        while (title > starts.last &&
            (lines[title].trim().isEmpty || _isFact(lines[title]))) {
          title--;
        }
        starts.add(title);
        seenSteps = false;
      }
      seenIngredients = true;
    }
  }
  return [
    for (final (i, start) in starts.indexed)
      lines.sublist(start, i + 1 < starts.length ? starts[i + 1] : null),
  ];
}

bool _isFact(String line) =>
    line.length < 80 &&
    (_servingsIn(line) != null ||
        durationsIn(line).isNotEmpty &&
            (_prepTime.hasMatch(line) || _cookTime.hasMatch(line)));

Recipe _readOne(List<String> lines, String language) {
  final recipe = Recipe(originalLocale: language);
  final intro = <String>[];
  final ingredients = <String>[];
  final steps = <String>[];
  final extra = <String>[];
  if (lines.any((l) => _heading(l) != null)) {
    var part = intro;
    for (final line in lines) {
      final heading = _heading(line);
      if (heading != null) {
        part = heading.ingredients ? ingredients : steps;
        recipe.servings ??= _servingsIn(line);
        if (heading.rest.isEmpty) continue;
        heading.ingredients
            ? ingredients.addAll(heading.rest.split(RegExp(', ')))
            : steps.add(heading.rest);
      } else if (part != intro && _otherHeading.hasMatch(line)) {
        part = extra..add(line);
      } else {
        part.add(line);
      }
    }
    if (ingredients.isEmpty) {
      ingredients.addAll(intro.where(_looksLikeIngredient));
      intro.removeWhere(_looksLikeIngredient);
    }
  } else {
    // Without headings, the amounts tell where the ingredients are.
    final first = lines.indexWhere(_looksLikeIngredient);
    final last = lines.lastIndexWhere(_looksLikeIngredient);
    if (last > first) {
      intro.addAll(lines.take(first));
      ingredients.addAll(lines.sublist(first, last + 1));
      steps.addAll(lines.skip(last + 1));
    } else {
      final title = lines.indexWhere((l) => l.trim().isNotEmpty);
      final hasTitle =
          title >= 0 &&
          _isTitle(lines[title]) &&
          lines.skip(title + 1).any((l) => l.trim().isNotEmpty);
      if (hasTitle) intro.add(lines[title]);
      steps.addAll(lines.skip(hasTitle ? title + 1 : 0));
    }
  }

  for (final line in [...intro, ...steps].where(_isFact)) {
    recipe.servings ??= _servingsIn(line);
    // Both times may share a line.
    final cook = _cookTime.firstMatch(line)?.start;
    final prep = _prepTime.firstMatch(line)?.start;
    int? minutes(int? from, int? other) {
      if (from == null) return null;
      final to = other != null && other > from ? other : line.length;
      final found = durationsIn(line.substring(from, to)).firstOrNull;
      return found == null ? null : (found / 60).round();
    }

    recipe
      ..prepMinutes ??= minutes(prep, cook)
      ..cookMinutes ??= minutes(cook, prep);
  }
  intro.removeWhere((l) => l.trim().isEmpty || _isFact(l));
  steps.removeWhere(_isFact);
  if (intro.isNotEmpty && _isTitle(intro.first)) {
    recipe.title[language] = cleanLine(intro.removeAt(0));
  }
  recipe.description[language] = [...intro, ...extra].join('\n').trim();
  recipe.ingredients = [
    for (final line in ingredients)
      if (!line.trim().endsWith(':') && !_isFact(line))
        ?parseIngredient(line, language),
  ];
  recipe.steps = [for (final s in _joinSteps(steps)) stepFromText(s, language)];
  linkIngredients(recipe);
  return recipe;
}

bool _isTitle(String line) =>
    line.trim().length <= 90 &&
    !RegExp(r'[.!?:;,]$').hasMatch(line.trim()) &&
    !_stepNumber.hasMatch(line);

bool _looksLikeIngredient(String line) =>
    line.length < 80 &&
    startsWithAmount(line) &&
    !_stepNumber.hasMatch(line) &&
    !_isFact(line) &&
    !RegExp(r'[.!?]$').hasMatch(line.trim());

/// Puts lines that belong together, for example from a photo, into one step.
List<String> _joinSteps(List<String> lines) {
  final numbered = lines.any(_stepNumber.hasMatch);
  final full = RegExp(r'[.!?:]$');
  final sentences = lines.any((l) => full.hasMatch(l.trim()));
  final result = <String>[];
  var open = false;
  for (final line in lines) {
    final text = cleanLine(line.replaceFirst(_stepNumber, ''));
    final isNew = numbered ? _stepNumber.hasMatch(line) : !open;
    if (isNew && numbered) result.add('');
    if (text.isEmpty) {
      open = false;
      continue;
    }
    if (result.isEmpty || isNew && !numbered) {
      result.add(text);
    } else if (result.last.isEmpty) {
      result.last = text;
    } else if (RegExp(r'\p{L}-$', unicode: true).hasMatch(result.last) &&
        text[0] == text[0].toLowerCase()) {
      // A word divided over two lines.
      result.last = result.last.substring(0, result.last.length - 1) + text;
    } else {
      result.last += ' $text';
    }
    open = sentences && !full.hasMatch(text);
  }
  result.removeWhere((s) => s.isEmpty);
  if (result.length == 1 && result.single.length > 300) {
    return result.single.split(RegExp(r'(?<=[.!?])\s+'));
  }
  return result;
}

RecipeStep stepFromText(String text, String language) {
  final durations = durationsIn(text);
  final step = RecipeStep(
    // With several durations there is no telling which one to time.
    timerSeconds: durations.length == 1 && durations.single <= 24 * 3600
        ? durations.single
        : null,
  );
  step.instruction[language] = text;
  return step;
}

const _endings = {'', 's', 'n', 'en', 'es', 'eren', 'je', 'jes'};

/// Links each step to the ingredients that it names.
void linkIngredients(Recipe recipe) {
  final language = recipe.originalLocale;
  bool same(String a, String b) {
    final (short, long) = a.length <= b.length ? (a, b) : (b, a);
    return long.startsWith(short) &&
        _endings.contains(long.substring(short.length));
  }

  for (final step in recipe.steps) {
    final words = searchWords(step.instruction[language] ?? '');
    step.ingredientIds = [
      for (final i in recipe.ingredients)
        // What an ingredient is, usually comes last: "fresh basil".
        if (searchWords(i.name[language] ?? '') case [..., final noun]
            when noun.length > 1 && words.any((w) => same(w, noun)))
          i.id,
    ];
  }
}
