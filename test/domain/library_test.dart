import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/domain/aisles.dart';
import 'package:recipeflow/domain/library.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';

RecipeSummary _recipe(
  String en,
  String nl, {
  String ingredients = '',
  int? minutes,
  Category? category,
  Difficulty? difficulty,
  String? cuisine,
  bool favourite = false,
  int day = 1,
  DateTime? lastCooked,
}) => RecipeSummary(
  id: en,
  originalLocale: 'en',
  title: LocalText(en: en, nl: nl),
  status: RecipeStatus.ready,
  createdAt: DateTime(2026, 1, day),
  minutes: minutes,
  category: category,
  difficulty: difficulty,
  cuisine: cuisine,
  favourite: favourite,
  lastCooked: lastCooked,
  searchText: '$en $nl $ingredients',
);

void main() {
  final all = [
    _recipe(
      'Tomato pasta',
      'Tomatenpasta',
      ingredients: 'Garlic Knoflook',
      minutes: 30,
      category: Category.dinner,
      difficulty: Difficulty.easy,
      cuisine: 'Italian',
      favourite: true,
      day: 1,
    ),
    _recipe(
      'Leek soup',
      'Preisoep',
      ingredients: 'Leek Prei Crème fraîche',
      minutes: 45,
      category: Category.soup,
      day: 2,
      lastCooked: DateTime(2026, 3),
    ),
    _recipe('Boiled eggs', 'Gekookte eieren', day: 3),
  ];
  List<String> find(LibraryFilter filter, [String language = 'en']) => [
    for (final r in filter.apply(all, language)) r.id,
  ];

  test('finds recipes in both languages', () {
    for (final query in ['tomaat', 'tomato', 'Tomaten', 'KNOFLOOK past']) {
      expect(find(LibraryFilter(query: query)), [
        'Tomato pasta',
      ], reason: query);
    }
    expect(find(const LibraryFilter(query: 'soep')), ['Leek soup']);
    expect(find(const LibraryFilter(query: 'creme')), ['Leek soup']);
    expect(find(const LibraryFilter(query: 'ei')), ['Boiled eggs']);
    expect(find(const LibraryFilter(query: 'tomaat prei')), isEmpty);
  });

  test('filters combine', () {
    expect(find(const LibraryFilter(favourites: true)), ['Tomato pasta']);
    expect(find(const LibraryFilter(category: Category.soup)), ['Leek soup']);
    expect(find(const LibraryFilter(cuisine: 'Italian')), ['Tomato pasta']);
    expect(find(const LibraryFilter(maxMinutes: 30)), ['Tomato pasta']);
    expect(
      find(const LibraryFilter(maxMinutes: 60, difficulty: Difficulty.easy)),
      ['Tomato pasta'],
    );
    expect(
      find(const LibraryFilter(maxMinutes: 60, category: Category.salad)),
      isEmpty,
    );
  });

  test('sorts by the shown name, date added and last cooked', () {
    expect(find(const LibraryFilter()), [
      'Boiled eggs',
      'Leek soup',
      'Tomato pasta',
    ]);
    expect(find(const LibraryFilter(), 'nl'), [
      'Boiled eggs',
      'Leek soup',
      'Tomato pasta',
    ]);
    expect(
      find(const LibraryFilter(sort: RecipeSort.newest)).first,
      'Boiled eggs',
    );
    expect(find(const LibraryFilter(sort: RecipeSort.lastCooked)), [
      'Leek soup',
      'Boiled eggs',
      'Tomato pasta',
    ]);
  });

  test('suggests a section in the shop', () {
    for (final (name, aisle) in [
      ('Olive oil', Aisle.pantry),
      ('Coconut milk', Aisle.pantry),
      ('Melk', Aisle.dairyAndEggs),
      ('Eieren', Aisle.dairyAndEggs),
      ('Vastkokende aardappelen', Aisle.produce),
      ('Kipfilet', Aisle.meatAndFish),
      ('Gemalen kaneel', Aisle.spices),
      ('Unobtainium', Aisle.other),
    ]) {
      expect(suggestAisle(LocalText(en: name)), aisle, reason: name);
    }
  });
}
