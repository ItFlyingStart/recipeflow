import 'dart:convert';

import '../recipe.dart';
import '../recipe_types.dart';
import 'ai_answer.dart';
import 'recipe_text.dart';

/// A question for any AI chat, in another app. The user copies the answer back,
/// which [parseChatAnswer] reads. [request] is what the user wants, or a recipe
/// they already have.
String chatPrompt(String request, {required String language}) =>
    '''
Write a recipe that I can import in my cooking app.

What I want:
${request.trim()}

Rules:
- Write the recipe in ${language == 'nl' ? 'Dutch' : 'English'}.
- If I gave you an existing recipe, keep its amounts, times and temperatures, and use null for what it does not say. If you cannot open a link that I gave, tell me so and do not guess what it says.
- One ingredient per entry, amount first, then the name, then details after a comma: "400 g tomatoes, chopped". Use only g, kg, ml, l, tsp, tbsp, cup, piece, clove, slice, can or bunch, or no unit: "2 eggs". Without an exact amount, write "salt, to taste". Add "(optional)" where that applies.
- "preparation" is what to do before cooking starts, such as preheating the oven.
- One action per step, in order. Call ingredients by the same name as in the list. Write times as digits, such as "10 minutes", with at most one time per step. Give oven temperatures in °C, and say how to tell that food is done.
- "category" is one of: ${Category.values.map((c) => c.name).join(', ')}. "difficulty" is one of: ${Difficulty.values.map((d) => d.name).join(', ')}.
- Answer with one code block that contains only valid JSON in exactly this form, and nothing after it:

```json
{"recipes":[{"title":"","description":"","servings":4,"prepMinutes":10,"cookMinutes":20,"cuisine":"","category":"dinner","difficulty":"easy","ingredients":[""],"preparation":[""],"steps":[""]}]}
```''';

/// Whether [text] is, or contains, an answer to [chatPrompt]. It may be
/// incomplete.
bool isChatAnswer(String text) =>
    text.contains('{') &&
    RegExp('["“”](?:recipes|ingredients|steps)["“”]\\s*:').hasMatch(text);

/// Reads the recipes in an answer to [chatPrompt], with or without words around
/// it. Throws a [FormatException] when it is incomplete.
List<Recipe> parseChatAnswer(String answer, {required String language}) {
  final start = answer.indexOf('{');
  final end = answer.lastIndexOf('}');
  if (start < 0 || end < start) throw const FormatException('No JSON');
  final text = answer.substring(start, end + 1);
  Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    // Some apps make the quotes curly, and some models add a last comma.
    json = jsonDecode(
      text
          .replaceAll(RegExp('[“”]'), '"')
          .replaceAll('\u00A0', ' ')
          .replaceAllMapped(RegExp(r',(\s*[\]}])'), (m) => m[1]!),
    );
  }
  return recipesFromJson(
    json is Map<String, Object?> && !json.containsKey('recipes')
        ? {
            'recipes': [json],
          }
        : json,
    detectLanguage(text, language),
  );
}
