import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/cooking.dart';
import '../domain/recipe.dart';
import '../domain/recipe_types.dart';
import 'database.dart';

class CookingRepository {
  CookingRepository(this._db);

  final AppDatabase _db;

  /// The session in progress, if any. There is at most one.
  Stream<CookingSession?> watchActive() => _db
      .changesOf({_db.sessions, _db.sessionChecks})
      .asyncMap((_) => active());

  Future<CookingSession?> active() => _db.transaction(() async {
    final row =
        await (_db.select(_db.sessions)
              ..where((t) => t.status.equalsValue(SessionStatus.active))
              ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    final checks = await (_db.select(
      _db.sessionChecks,
    )..where((t) => t.sessionId.equals(row.id) & t.checked)).get();
    final recipe = Recipe.fromJson(
      jsonDecode(row.snapshot) as Map<String, Object?>,
    );
    return CookingSession(
      id: row.id,
      recipe: recipe,
      portions: row.servings,
      step: row.currentStep?.clamp(0, recipe.steps.length - 1),
      checked: {for (final c in checks) c.checklistItemId},
    );
  });

  /// Starts cooking, which stops any other session.
  Future<void> start(Recipe recipe, {double? portions}) =>
      _db.transaction(() async {
        final other = await active();
        if (other != null) await stop(other.id);
        await _db
            .into(_db.sessions)
            .insert(
              SessionsCompanion.insert(
                id: newId(),
                recipeId: recipe.id,
                recipeRevision: recipe.revision,
                snapshot: jsonEncode(recipe.toJson()),
                servings: Value(portions),
                status: SessionStatus.active,
                startedAt: clock.now(),
              ),
            );
      });

  Future<void> setStep(String sessionId, int? step) =>
      _update(sessionId, SessionsCompanion(currentStep: Value(step)));

  Future<void> setChecked(String sessionId, String itemId, bool checked) => _db
      .into(_db.sessionChecks)
      .insertOnConflictUpdate(
        SessionChecksCompanion.insert(
          sessionId: sessionId,
          checklistItemId: itemId,
          checked: checked,
        ),
      );

  Future<void> complete(String sessionId, {int? rating, String? notes}) =>
      _db.transaction(() async {
        await _deleteTimers(sessionId);
        await _update(
          sessionId,
          SessionsCompanion(
            status: const Value(SessionStatus.completed),
            completedAt: Value(clock.now()),
            rating: Value(rating),
            notes: Value(notes),
          ),
        );
      });

  Future<void> stop(String sessionId) => _db.transaction(() async {
    await _deleteTimers(sessionId);
    await _update(
      sessionId,
      const SessionsCompanion(status: Value(SessionStatus.stopped)),
    );
  });

  Future<void> _update(String id, SessionsCompanion change) =>
      (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(change);

  Future<void> _deleteTimers(String sessionId) => (_db.delete(
    _db.timers,
  )..where((t) => t.sessionId.equals(sessionId))).go();

  /// Newest first.
  Stream<List<CookedMeal>> watchHistory(String recipeId) =>
      (_db.select(_db.sessions)
            ..where(
              (t) =>
                  t.recipeId.equals(recipeId) &
                  t.status.equalsValue(SessionStatus.completed),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
          .watch()
          .map(
            (rows) => [
              for (final row in rows)
                CookedMeal(
                  date: row.completedAt!,
                  rating: row.rating,
                  notes: row.notes,
                ),
            ],
          );

  /// In the order in which they were started.
  Stream<List<CookingTimer>> watchTimers() =>
      (_db.select(_db.timers)
            ..orderBy([(t) => OrderingTerm.asc(t.notificationId)]))
          .watch()
          .map((rows) => rows.map(_timer).toList());

  Future<List<CookingTimer>> timers() async =>
      (await _db.select(_db.timers).get()).map(_timer).toList();

  Future<List<CookingTimer>> timersOfRecipe(String recipeId) async {
    final query = _db.select(_db.timers).join([
      innerJoin(
        _db.sessions,
        _db.sessions.id.equalsExp(_db.timers.sessionId),
        useColumns: false,
      ),
    ])..where(_db.sessions.recipeId.equals(recipeId));
    return [
      for (final row in await query.get()) _timer(row.readTable(_db.timers)),
    ];
  }

  Future<CookingTimer> addTimer(
    String sessionId,
    String label,
    Duration total,
  ) => _db.transaction(() async {
    final highest = _db.timers.notificationId.max();
    final last = await (_db.selectOnly(
      _db.timers,
    )..addColumns([highest])).getSingle();
    final row = await _db
        .into(_db.timers)
        .insertReturning(
          TimersCompanion.insert(
            id: newId(),
            sessionId: sessionId,
            label: label,
            totalSeconds: total.inSeconds,
            endAt: Value(clock.now().add(total).millisecondsSinceEpoch),
            status: TimerStatus.running,
            notificationId: (last.read(highest) ?? 0) + 1,
          ),
        );
    return _timer(row);
  });

  Future<void> pauseTimer(CookingTimer timer) => _updateTimer(
    timer,
    TimersCompanion(
      status: const Value(TimerStatus.paused),
      endAt: const Value(null),
      // At least a second, or it could not be resumed.
      remainingSeconds: Value(
        (timer.remaining(clock.now()).inMilliseconds / 1000).ceil().clamp(
          1,
          timer.total.inSeconds,
        ),
      ),
    ),
  );

  Future<CookingTimer> resumeTimer(CookingTimer timer) async {
    final end = clock.now().add(timer.left!);
    await _updateTimer(
      timer,
      TimersCompanion(
        status: const Value(TimerStatus.running),
        endAt: Value(end.millisecondsSinceEpoch),
        remainingSeconds: const Value(null),
      ),
    );
    return CookingTimer(
      id: timer.id,
      sessionId: timer.sessionId,
      label: timer.label,
      total: timer.total,
      status: TimerStatus.running,
      notificationId: timer.notificationId,
      endAt: end,
    );
  }

  Future<void> finishTimer(CookingTimer timer) => _updateTimer(
    timer,
    const TimersCompanion(status: Value(TimerStatus.finished)),
  );

  Future<void> deleteTimer(CookingTimer timer) =>
      (_db.delete(_db.timers)..where((t) => t.id.equals(timer.id))).go();

  Future<void> _updateTimer(CookingTimer timer, TimersCompanion change) =>
      (_db.update(
        _db.timers,
      )..where((t) => t.id.equals(timer.id))).write(change);

  static CookingTimer _timer(TimerRow row) => CookingTimer(
    id: row.id,
    sessionId: row.sessionId,
    label: row.label,
    total: Duration(seconds: row.totalSeconds),
    status: row.status,
    notificationId: row.notificationId,
    endAt: switch (row.endAt) {
      null => null,
      final millis => DateTime.fromMillisecondsSinceEpoch(millis),
    },
    left: switch (row.remainingSeconds) {
      null => null,
      final seconds => Duration(seconds: seconds),
    },
  );
}
