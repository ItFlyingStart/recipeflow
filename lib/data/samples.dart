import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';

import '../domain/recipe.dart';
import '../services/media_store.dart';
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

/// Adds the sample recipes that are not in the cookbook yet, with their photos.
Future<void> addSamples(
  RecipeRepository repository,
  MediaStore media,
  AssetBundle bundle,
) async {
  for (final recipe in await loadSamples(bundle)) {
    if (await repository.load(recipe.id) != null) continue;
    recipe
      ..revision = 1
      ..createdAt = clock.now()
      ..updatedAt = clock.now();
    for (final photo in recipe.media) {
      final data = await bundle.load('assets/samples/${photo.file}');
      await media.addBytes(photo.file!, Uint8List.sublistView(data));
    }
    await repository.write(recipe);
  }
}
