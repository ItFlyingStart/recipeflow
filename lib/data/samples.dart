import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';

import '../domain/recipe.dart';
import 'recipe_repository.dart';

Future<List<Recipe>> loadSamples(AssetBundle bundle) async {
  final json = jsonDecode(
    await bundle.loadString('assets/samples/recipes.json'),
  ) as Map<String, Object?>;
  return [
    for (final recipe in json['recipes']! as List)
      Recipe.fromJson(recipe as Map<String, Object?>),
  ];
}

/// Adds the sample recipes that are not in the cookbook yet.
Future<void> addSamples(RecipeRepository repository, AssetBundle bundle) async {
  for (final recipe in await loadSamples(bundle)) {
    if (await repository.load(recipe.id) != null) continue;
    recipe
      ..revision = 1
      ..createdAt = clock.now()
      ..updatedAt = clock.now();
    await repository.write(recipe);
  }
}
