// Stored by name in the database and in backups: renaming a value needs a
// migration.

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
