// Stored by name in the database and in backups: renaming a value needs a
// migration.

/// How an imported recipe came into the app.
enum ImportMethod {
  text,
  photo,
  transcript,
  link,

  /// Sorted by the AI on the phone.
  localAi,

  /// Written by an AI in another app, and copied from there.
  chatAi,
}

enum RecipeStatus { draft, ready }

enum Difficulty { easy, medium, hard }

enum MediaKind { photo, video, link }

enum SessionStatus { active, completed, stopped }

enum TimerStatus { running, paused, finished }

/// Where an ingredient is found in the shop; groups the shopping list.
enum Aisle {
  produce,
  meatAndFish,
  dairyAndEggs,
  bakery,
  pantry,
  spices,
  frozen,
  drinks,
  other,
}

enum Category {
  breakfast,
  lunch,
  dinner,
  soup,
  salad,
  side,
  dessert,
  baking,
  snack,
  drink,
}

enum Unit {
  g,
  kg,
  ml,
  l,
  tsp,
  tbsp,
  cup,
  piece,
  clove,
  slice,
  can,
  bunch;

  /// Weighed or measured, so written as a decimal and not as a fraction.
  bool get isMetric => index <= l.index;
}
