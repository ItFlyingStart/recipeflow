import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/domain/links.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';

import '../support.dart';

void main() {
  test('texts fall back to the original language', () {
    final both = LocalText(en: 'Soup', nl: 'Soep');
    expect(both.resolve('nl', 'en'), 'Soep');
    expect(LocalText(en: 'Soup').resolve('nl', 'en'), 'Soup');
    expect(LocalText(nl: 'Soep').resolve('en', 'en'), 'Soep');
    expect(LocalText().resolve('en', 'en'), '');
  });

  test('survives JSON', () {
    final recipe = fullRecipe();
    final json = jsonEncode(recipe.toJson());
    final copy = Recipe.fromJson(jsonDecode(json) as Map<String, Object?>);
    expect(jsonEncode(copy.toJson()), json);
  });

  test('a copy with new ids shares none and keeps its links', () {
    final recipe = fullRecipe();
    final copy = recipe.withNewIds();
    Set<String> ids(Recipe r) => {
      r.id,
      for (final i in r.ingredients) i.id,
      for (final p in r.prepItems) p.id,
      for (final s in r.steps) s.id,
      for (final m in r.media) m.id,
    };
    expect(ids(recipe).intersection(ids(copy)), isEmpty);
    expect(
      copy.ingredientsOf(copy.steps.first).single.name.en,
      recipe.ingredientsOf(recipe.steps.first).single.name.en,
    );
    expect(copy.media.last.stepId, copy.steps.first.id);
  });

  test('needs a title and complete steps before cooking', () {
    final recipe = Recipe(
      originalLocale: 'en',
      title: LocalText(en: 'Soup'),
    );
    expect(recipe.status, RecipeStatus.draft);
    recipe.steps.add(RecipeStep(instruction: LocalText(en: 'Boil.')));
    expect(recipe.status, RecipeStatus.ready);
    recipe.steps.add(RecipeStep(title: LocalText(en: 'Serve')));
    expect(recipe.status, RecipeStatus.draft);
  });

  test('refuses damaged recipes', () {
    for (final change in <String, Object?>{
      'originalLocale': 'xx',
      'title': 'Soup',
      'category': 'nonsense',
      'servings': -2,
      'cookMinutes': -1,
      'steps': [
        {
          'id': 's',
          'instruction': {'en': 'x'},
          'ingredientIds': ['unknown'],
        },
      ],
      'media': [
        {'id': 'm', 'kind': 'photo'},
      ],
    }.entries) {
      final json = fullRecipe().toJson()..[change.key] = change.value;
      expect(
        () => Recipe.fromJson(json),
        throwsA(anyOf(isFormatException, isA<TypeError>())),
        reason: change.key,
      );
    }
  });

  test('the samples are complete in both languages', () {
    final json = jsonDecode(
      File('assets/samples/recipes.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final recipes = [
      for (final r in json['recipes']! as List)
        Recipe.fromJson(r as Map<String, Object?>),
    ];
    expect(recipes, hasLength(6));
    final ids = <String>{};
    for (final r in recipes) {
      expect(r.isCookable, isTrue);
      for (final text in [
        r.title,
        r.description,
        for (final i in r.ingredients) i.name,
        for (final p in r.prepItems) p.text,
        for (final s in r.steps) ...[s.title, s.instruction],
        for (final i in r.ingredients)
          if (!i.freeText.isEmpty) i.freeText,
      ]) {
        expect(text.en, isNotNull);
        expect(text.nl, isNotNull);
      }
      for (final id in [
        r.id,
        for (final i in r.ingredients) i.id,
        for (final p in r.prepItems) p.id,
        for (final s in r.steps) s.id,
      ]) {
        expect(ids.add(id), isTrue, reason: id);
      }
    }
  });

  test('accepts only complete https addresses', () {
    expect(parseHttps(' https://example.com/a?b=c '), isNotNull);
    for (final text in [
      'http://example.com',
      'example.com',
      'https://',
      'javascript:alert(1)',
      'https://user:pass@example.com',
      '',
    ]) {
      expect(parseHttps(text), isNull, reason: text);
    }
  });
}
