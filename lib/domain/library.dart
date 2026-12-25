import 'recipe.dart';
import 'recipe_types.dart';

/// What lists show of a recipe.
class RecipeSummary {
  RecipeSummary({
    required this.id,
    required this.originalLocale,
    required this.title,
    required this.status,
    required this.createdAt,
    this.category,
    this.cuisine,
    this.minutes,
    this.difficulty,
    this.favourite = false,
    this.lastCooked,
    this.cover,
    String searchText = '',
  }) : words = searchWords(searchText).toSet();

  final String id;
  final String originalLocale;
  final LocalText title;
  final RecipeStatus status;
  final DateTime createdAt;
  final Category? category;
  final String? cuisine;

  /// Preparing and cooking together.
  final int? minutes;
  final Difficulty? difficulty;
  final bool favourite;
  final DateTime? lastCooked;

  /// File name of the cover photo.
  final String? cover;

  /// Words from the titles, descriptions, cuisine and ingredients in both
  /// languages.
  final Set<String> words;
}

enum RecipeSort { name, newest, lastCooked }

class LibraryFilter {
  const LibraryFilter({
    this.query = '',
    this.favourites = false,
    this.category,
    this.cuisine,
    this.maxMinutes,
    this.difficulty,
    this.sort = RecipeSort.name,
  });

  final String query;
  final bool favourites;
  final Category? category;
  final String? cuisine;
  final int? maxMinutes;
  final Difficulty? difficulty;
  final RecipeSort sort;

  /// Whether some recipes may be hidden.
  bool get isActive =>
      query.trim().isNotEmpty ||
      favourites ||
      category != null ||
      cuisine != null ||
      maxMinutes != null ||
      difficulty != null;

  List<RecipeSummary> apply(List<RecipeSummary> recipes, String language) {
    final wanted = searchWords(query);
    final result = [
      for (final r in recipes)
        if ((!favourites || r.favourite) &&
            (category == null || r.category == category) &&
            (cuisine == null || r.cuisine == cuisine) &&
            (maxMinutes == null ||
                (r.minutes ?? maxMinutes! + 1) <= maxMinutes!) &&
            (difficulty == null || r.difficulty == difficulty) &&
            wanted.every((w) => r.words.any((word) => _matches(word, w))))
          r,
    ];
    final names = {
      for (final r in result)
        r.id: _plain(r.title.resolve(language, r.originalLocale)),
    };
    int byName(RecipeSummary a, RecipeSummary b) =>
        names[a.id]!.compareTo(names[b.id]!);
    int byDate(DateTime? a, DateTime? b) => a == null || b == null
        ? (a == null ? 1 : 0) - (b == null ? 1 : 0)
        : b.compareTo(a);
    result.sort((a, b) {
      final order = switch (sort) {
        RecipeSort.name => 0,
        RecipeSort.newest => byDate(a.createdAt, b.createdAt),
        RecipeSort.lastCooked => byDate(a.lastCooked, b.lastCooked),
      };
      return order != 0 ? order : byName(a, b);
    });
    return result;
  }

  /// Longer words also match inside compounds ("soep" in "tomatensoep"); short
  /// ones only at the start, so "ei" does not match "prei".
  static bool _matches(String word, String wanted) =>
      wanted.length <= 3 ? word.startsWith(wanted) : word.contains(wanted);
}

const _accents = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'ñ': 'n', 'ÿ': 'y',
};

String _plain(String text) =>
    text.toLowerCase().split('').map((c) => _accents[c] ?? c).join();

final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final _doubled = RegExp(r'(\p{L})\1+', unicode: true);

/// Splits [text] into comparable words: lower case, without accents, and with
/// doubled letters reduced to one. In Dutch those come and go between singular
/// and plural: "tomaat" and "tomaten", "bes" and "bessen".
List<String> searchWords(String text) =>
    _plain(text)
        .split(_separators)
        .where((w) => w.isNotEmpty)
        .map((w) => w.replaceAllMapped(_doubled, (m) => m[1]!))
        .toList();
