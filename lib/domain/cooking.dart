import 'recipe.dart';
import 'recipe_types.dart';

/// A timer that remembers when it ends instead of counting, so closing the app
/// or a late tick never makes it drift.
class CookingTimer {
  const CookingTimer({
    required this.id,
    required this.sessionId,
    required this.label,
    required this.total,
    required this.status,
    required this.notificationId,
    this.endAt,
    this.left,
  });

  final String id;
  final String sessionId;
  final String label;
  final Duration total;
  final TimerStatus status;

  /// Identifies its Android notification.
  final int notificationId;

  /// When it ends or ended; null while paused.
  final DateTime? endAt;

  /// What was left when it was paused.
  final Duration? left;

  /// Negative once the time is up.
  Duration remaining(DateTime now) => endAt?.difference(now) ?? left ?? total;

  bool isDue(DateTime now) =>
      status == TimerStatus.running && !endAt!.isAfter(now);
}

/// One time that a recipe is cooked.
class CookingSession {
  const CookingSession({
    required this.id,
    required this.recipe,
    required this.portions,
    required this.step,
    required this.checked,
  });

  final String id;

  /// The recipe as it was when cooking started.
  final Recipe recipe;
  final double? portions;

  /// Null while preparing.
  final int? step;

  /// Ids of the finished lines of the preparation list.
  final Set<String> checked;
}

/// A finished session.
class CookedMeal {
  const CookedMeal({required this.date, this.rating, this.notes});

  final DateTime date;
  final int? rating;
  final String? notes;
}

/// "1:05" or "1:02:03". Rounds up, so that a timer shows 0:00 only at the end.
String formatClock(Duration duration) {
  final seconds = (duration.abs().inMilliseconds / 1000).ceil();
  String two(int value) => value.toString().padLeft(2, '0');
  final (hours, minutes) = (seconds ~/ 3600, seconds ~/ 60 % 60);
  return hours > 0
      ? '$hours:${two(minutes)}:${two(seconds % 60)}'
      : '$minutes:${two(seconds % 60)}';
}
