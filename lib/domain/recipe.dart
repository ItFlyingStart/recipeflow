import 'package:uuid/uuid.dart';

import 'recipe_types.dart';

String newId() => const Uuid().v4();

/// A text in one or both app languages.
class LocalText {
  LocalText({this.en, this.nl});

  factory LocalText.fromJson(Object? json) => switch (json) {
    null => LocalText(),
    {'en': final String? en, 'nl': final String? nl} => LocalText(
      en: en,
      nl: nl,
    ),
    {'en': final String en} => LocalText(en: en),
    {'nl': final String nl} => LocalText(nl: nl),
    Map(isEmpty: true) => LocalText(),
    _ => throw const FormatException('Bad text'),
  };

  String? en;
  String? nl;

  String? operator [](String language) => language == 'nl' ? nl : en;

  void operator []=(String language, String? value) {
    final text = value == null || value.trim().isEmpty ? null : value.trim();
    language == 'nl' ? nl = text : en = text;
  }

  bool get isEmpty => en == null && nl == null;

  /// The text in [language], else in the [original] language of the recipe,
  /// else in any language.
  String resolve(String language, String original) =>
      this[language] ?? this[original] ?? en ?? nl ?? '';

  Map<String, Object?> toJson() => {'en': ?en, 'nl': ?nl};
}

// The classes below are plain, editable data. The repository hands out a fresh
// object each time, so changing one never affects another screen.

class Ingredient {
  Ingredient({
    String? id,
    LocalText? name,
    this.quantity,
    this.unit,
    LocalText? freeText,
    this.optional = false,
    this.notes,
    this.aisle,
  }) : id = id ?? newId(),
       name = name ?? LocalText(),
       freeText = freeText ?? LocalText();

  factory Ingredient.fromJson(Map<String, Object?> json) => Ingredient(
    id: json['id'] as String?,
    name: LocalText.fromJson(json['name']),
    quantity: _amount(json['quantity']),
    unit: _enum(Unit.values, json['unit']),
    freeText: LocalText.fromJson(json['freeText']),
    optional: json['optional'] as bool? ?? false,
    notes: json['notes'] as String?,
    aisle: _enum(Aisle.values, json['aisle']),
  );

  String id;
  LocalText name;
  double? quantity;
  Unit? unit;

  /// An amount in words, such as "a pinch". Never scaled.
  LocalText freeText;
  bool optional;
  String? notes;
  Aisle? aisle;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name.toJson(),
    'quantity': ?quantity,
    'unit': ?unit?.name,
    if (!freeText.isEmpty) 'freeText': freeText.toJson(),
    if (optional) 'optional': true,
    'notes': ?notes,
    'aisle': ?aisle?.name,
  };
}

/// Something to do before cooking starts.
class PrepItem {
  PrepItem({String? id, LocalText? text})
    : id = id ?? newId(),
      text = text ?? LocalText();

  factory PrepItem.fromJson(Map<String, Object?> json) => PrepItem(
    id: json['id'] as String?,
    text: LocalText.fromJson(json['text']),
  );

  String id;
  LocalText text;

  Map<String, Object?> toJson() => {'id': id, 'text': text.toJson()};
}

class RecipeStep {
  RecipeStep({
    String? id,
    LocalText? title,
    LocalText? instruction,
    List<String>? ingredientIds,
    this.timerSeconds,
  }) : id = id ?? newId(),
       title = title ?? LocalText(),
       instruction = instruction ?? LocalText(),
       ingredientIds = ingredientIds ?? [];

  factory RecipeStep.fromJson(Map<String, Object?> json) => RecipeStep(
    id: json['id'] as String?,
    title: LocalText.fromJson(json['title']),
    instruction: LocalText.fromJson(json['instruction']),
    ingredientIds: (json['ingredientIds'] as List? ?? [])
        .cast<String>()
        .toList(),
    timerSeconds: _whole(json['timerSeconds']),
  );

  String id;
  LocalText title;
  LocalText instruction;
  List<String> ingredientIds;
  int? timerSeconds;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title.toJson(),
    'instruction': instruction.toJson(),
    if (ingredientIds.isNotEmpty) 'ingredientIds': ingredientIds,
    'timerSeconds': ?timerSeconds,
  };
}

/// A photo, video or link of a recipe or of one of its steps.
class RecipeMedia {
  RecipeMedia({
    String? id,
    required this.kind,
    this.stepId,
    this.file,
    this.url,
    this.isCover = false,
  }) : id = id ?? newId();

  factory RecipeMedia.fromJson(Map<String, Object?> json) {
    final media = RecipeMedia(
      id: json['id'] as String?,
      kind: _enum(MediaKind.values, json['kind'])!,
      stepId: json['stepId'] as String?,
      file: json['file'] as String?,
      url: json['url'] as String?,
      isCover: json['isCover'] as bool? ?? false,
    );
    if ((media.kind == MediaKind.link ? media.url : media.file) == null) {
      throw const FormatException('Media without a file or link');
    }
    return media;
  }

  String id;
  final MediaKind kind;

  /// Null when it belongs to the recipe as a whole.
  String? stepId;

  /// Name inside the app's media folder.
  String? file;
  String? url;
  bool isCover;

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'stepId': ?stepId,
    'file': ?file,
    'url': ?url,
    if (isCover) 'isCover': true,
  };
}

class Recipe {
  Recipe({
    String? id,
    required this.originalLocale,
    LocalText? title,
    LocalText? description,
    this.category,
    this.cuisine,
    this.servings,
    this.prepMinutes,
    this.cookMinutes,
    this.difficulty,
    this.sourceUrl,
    this.creator,
    this.importMethod,
    this.reviewedAt,
    this.favourite = false,
    this.revision = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Ingredient>? ingredients,
    List<PrepItem>? prepItems,
    List<RecipeStep>? steps,
    List<RecipeMedia>? media,
  }) : id = id ?? newId(),
       title = title ?? LocalText(),
       description = description ?? LocalText(),
       createdAt = createdAt ?? _unknownDate,
       updatedAt = updatedAt ?? _unknownDate,
       ingredients = ingredients ?? [],
       prepItems = prepItems ?? [],
       steps = steps ?? [],
       media = media ?? [];

  /// Throws a [FormatException] or [TypeError] when [json] is not a recipe.
  factory Recipe.fromJson(Map<String, Object?> json) {
    List<T> all<T>(String key, T Function(Map<String, Object?>) parse) => [
      for (final entry in json[key] as List? ?? [])
        parse(entry as Map<String, Object?>),
    ];
    DateTime? date(String key) => switch (json[key]) {
      null => null,
      final value => DateTime.parse(value as String).toLocal(),
    };
    final locale = json['originalLocale'];
    if (locale != 'en' && locale != 'nl') {
      throw const FormatException('Unknown language');
    }
    final recipe = Recipe(
      id: json['id'] as String?,
      originalLocale: locale! as String,
      title: LocalText.fromJson(json['title']),
      description: LocalText.fromJson(json['description']),
      category: _enum(Category.values, json['category']),
      cuisine: json['cuisine'] as String?,
      servings: _amount(json['servings']),
      prepMinutes: _whole(json['prepMinutes']),
      cookMinutes: _whole(json['cookMinutes']),
      difficulty: _enum(Difficulty.values, json['difficulty']),
      sourceUrl: json['sourceUrl'] as String?,
      creator: json['creator'] as String?,
      importMethod: _enum(ImportMethod.values, json['importMethod']),
      reviewedAt: date('reviewedAt'),
      favourite: json['favourite'] as bool? ?? false,
      revision: _whole(json['revision']) ?? 0,
      createdAt: date('createdAt'),
      updatedAt: date('updatedAt'),
      ingredients: all('ingredients', Ingredient.fromJson),
      prepItems: all('prepItems', PrepItem.fromJson),
      steps: all('steps', RecipeStep.fromJson),
      media: all('media', RecipeMedia.fromJson),
    );
    final ingredients = {for (final i in recipe.ingredients) i.id};
    final steps = {for (final s in recipe.steps) s.id};
    if (recipe.steps.any((s) => !ingredients.containsAll(s.ingredientIds)) ||
        recipe.media.any(
          (m) => m.stepId != null && !steps.contains(m.stepId),
        )) {
      throw const FormatException('Unknown reference');
    }
    return recipe;
  }

  static final _unknownDate = DateTime.fromMillisecondsSinceEpoch(0);

  String id;
  final String originalLocale;
  LocalText title;
  LocalText description;
  Category? category;
  String? cuisine;
  double? servings;
  int? prepMinutes;
  int? cookMinutes;
  Difficulty? difficulty;
  String? sourceUrl;

  /// Who made the recipe, when it comes from someone else.
  String? creator;

  /// Null for a recipe that was typed in.
  ImportMethod? importMethod;

  /// When the user approved an imported recipe by saving it.
  DateTime? reviewedAt;
  bool favourite;
  int revision;
  DateTime createdAt;
  DateTime updatedAt;
  List<Ingredient> ingredients;
  List<PrepItem> prepItems;
  List<RecipeStep> steps;
  List<RecipeMedia> media;

  int? get totalMinutes => prepMinutes == null && cookMinutes == null
      ? null
      : (prepMinutes ?? 0) + (cookMinutes ?? 0);

  /// The media of [step], or of the recipe as a whole when that is null.
  Iterable<RecipeMedia> mediaOf(RecipeStep? step) =>
      media.where((m) => m.stepId == step?.id);

  RecipeMedia? get cover => media.where((m) => m.isCover).firstOrNull;

  /// Imported, and not yet approved by the user.
  bool get needsReview => importMethod != null && reviewedAt == null;

  /// Ready to cook: a title, and steps that all say what to do.
  bool get isCookable =>
      !title.isEmpty &&
      steps.isNotEmpty &&
      steps.every((s) => !s.instruction.isEmpty);

  RecipeStatus get status =>
      isCookable ? RecipeStatus.ready : RecipeStatus.draft;

  Iterable<Ingredient> ingredientsOf(RecipeStep step) =>
      ingredients.where((i) => step.ingredientIds.contains(i.id));

  Recipe copy() => Recipe.fromJson(toJson());

  /// The same recipe under new ids, so it can exist next to the original.
  Recipe withNewIds() {
    final result = copy()
      ..id = newId()
      ..revision = 0;
    final ids = <String, String>{};
    for (final i in result.ingredients) {
      i.id = ids[i.id] = newId();
    }
    for (final p in result.prepItems) {
      p.id = newId();
    }
    for (final s in result.steps) {
      s.id = ids[s.id] = newId();
      s.ingredientIds = [for (final id in s.ingredientIds) ids[id]!];
    }
    for (final m in result.media) {
      m
        ..id = newId()
        ..stepId = ids[m.stepId];
    }
    return result;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'originalLocale': originalLocale,
    'title': title.toJson(),
    'description': description.toJson(),
    'category': ?category?.name,
    'cuisine': ?cuisine,
    'servings': ?servings,
    'prepMinutes': ?prepMinutes,
    'cookMinutes': ?cookMinutes,
    'difficulty': ?difficulty?.name,
    'sourceUrl': ?sourceUrl,
    'creator': ?creator,
    'importMethod': ?importMethod?.name,
    'reviewedAt': ?reviewedAt?.toUtc().toIso8601String(),
    if (favourite) 'favourite': true,
    'revision': revision,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'ingredients': [for (final i in ingredients) i.toJson()],
    'prepItems': [for (final p in prepItems) p.toJson()],
    'steps': [for (final s in steps) s.toJson()],
    'media': [for (final m in media) m.toJson()],
  };
}

T? _enum<T extends Enum>(List<T> values, Object? name) {
  if (name == null) return null;
  return values.asNameMap()[name] ??
      (throw FormatException('Unknown value: $name'));
}

double? _amount(Object? json) {
  final value = (json as num?)?.toDouble();
  if (value != null && !(value > 0 && value.isFinite)) {
    throw const FormatException('Bad amount');
  }
  return value;
}

int? _whole(Object? json) {
  final value = json as int?;
  if (value != null && value < 0) throw const FormatException('Bad number');
  return value;
}
