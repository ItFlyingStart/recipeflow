import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';

import '../data/cooking_repository.dart';
import '../domain/cooking.dart';
import '../domain/recipe.dart';
import '../domain/recipe_types.dart';
import '../l10n/app_localizations.dart';
import 'bell.dart';
import 'notifications.dart';

/// Starts and ends cooking sessions, and keeps their timers, the notifications
/// and the bell in step.
///
/// While the app is open it rings by itself, exactly on time. A notification
/// is planned shortly after that moment, and cancelled when the app was there
/// to ring. So whatever happens to the app, exactly one of them rings.
class CookingService with WidgetsBindingObserver {
  CookingService(this._repository, this._notifications, this._bell) {
    WidgetsBinding.instance.addObserver(this);
    _timers = _repository.watchTimers().listen((timers) {
      _current = timers;
      _plan();
    });
  }

  static const _notificationDelay = Duration(seconds: 1);

  /// Timers that ended longer ago have already rung as a notification.
  static const _recent = Duration(seconds: 5);

  final CookingRepository _repository;
  final TimerNotifications _notifications;
  final Bell _bell;
  late final StreamSubscription<List<CookingTimer>> _timers;
  List<CookingTimer> _current = const [];
  Timer? _next;
  bool _open = true;

  /// Finished timers the user has not seen yet.
  final ringing = ValueNotifier<List<CookingTimer>>(const []);

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_timers.cancel());
    _next?.cancel();
    unawaited(_bell.stop());
    ringing.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _open =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _plan();
  }

  /// Waits for the timer that ends first. Does nothing in the background,
  /// where the notifications take over.
  void _plan() {
    _next?.cancel();
    if (!_open) return;
    final now = clock.now();
    final running = _current.where((t) => t.status == TimerStatus.running);
    if (running.any((t) => t.isDue(now))) {
      unawaited(_finishDue(now));
      return;
    }
    Duration? first;
    for (final timer in running) {
      final left = timer.remaining(now);
      if (first == null || left < first) first = left;
    }
    if (first != null) _next = Timer(first, _plan);
  }

  Future<void> _finishDue(DateTime now) async {
    final due = _current.where((t) => t.isDue(now)).toList();
    // Handled from here on, even if the database is slow to answer.
    _current = _current.where((t) => !due.contains(t)).toList();
    ringing.value = [...ringing.value, ...due];
    if (due.any((t) => now.difference(t.endAt!) < _recent)) {
      unawaited(_bell.ring());
    }
    for (final timer in due) {
      await _notifications.cancel(timer.notificationId);
      await _repository.finishTimer(timer);
    }
    _plan();
  }

  /// Stops the sound and hides the message.
  void silence() {
    ringing.value = const [];
    unawaited(_bell.stop());
  }

  Future<void> start(
    CookingSession session,
    String label,
    Duration total,
    AppLocalizations l10n,
  ) async => _schedule(
    await _repository.addTimer(session.id, label, total),
    session.recipe,
    l10n,
  );

  Future<void> pause(CookingTimer timer) async {
    await _repository.pauseTimer(timer);
    await _notifications.cancel(timer.notificationId);
  }

  Future<void> resume(
    CookingTimer timer,
    Recipe recipe,
    AppLocalizations l10n,
  ) async => _schedule(await _repository.resumeTimer(timer), recipe, l10n);

  Future<void> remove(CookingTimer timer) async {
    await _repository.deleteTimer(timer);
    await forget([timer]);
  }

  /// Starts cooking, which stops any other session.
  Future<void> startSession(Recipe recipe, {double? portions}) async {
    final timers = await _repository.timers();
    await _repository.start(recipe, portions: portions);
    await forget(timers);
  }

  Future<void> stopSession(CookingSession session) async {
    final timers = await _repository.timers();
    await _repository.stop(session.id);
    await forget(timers);
  }

  Future<void> completeSession(
    CookingSession session, {
    int? rating,
    String? notes,
  }) async {
    final timers = await _repository.timers();
    await _repository.complete(session.id, rating: rating, notes: notes);
    await forget(timers);
  }

  /// Runs [delete], which deletes a recipe, and then drops its timers.
  Future<void> deleteRecipe(
    String recipeId,
    Future<void> Function() delete,
  ) async {
    final timers = await _repository.timersOfRecipe(recipeId);
    await delete();
    await forget(timers);
  }

  Future<List<CookingTimer>> runningTimers() => _repository.timers();

  /// Drops notifications and messages of [timers], which no longer exist.
  Future<void> forget(List<CookingTimer> timers) async {
    final ids = {for (final t in timers) t.id};
    if (ringing.value.any((t) => ids.contains(t.id))) {
      ringing.value = [
        for (final t in ringing.value)
          if (!ids.contains(t.id)) t,
      ];
      if (ringing.value.isEmpty) unawaited(_bell.stop());
    }
    for (final timer in timers) {
      await _notifications.cancel(timer.notificationId);
    }
  }

  /// Plans the notifications again, now that they can be exact.
  Future<void> reschedule(Recipe recipe, AppLocalizations l10n) async {
    for (final timer in await _repository.timers()) {
      if (timer.status == TimerStatus.running) {
        await _schedule(timer, recipe, l10n);
      }
    }
  }

  Future<void> _schedule(
    CookingTimer timer,
    Recipe recipe,
    AppLocalizations l10n,
  ) async {
    final at = timer.endAt!.add(_notificationDelay);
    if (!at.isAfter(clock.now())) return;
    await _notifications.schedule(
      timer.notificationId,
      at,
      title: l10n.timerFinished(timer.label),
      body: l10n.timerNotice(
        recipe.title.resolve(l10n.localeName, recipe.originalLocale),
      ),
      channel: l10n.timerChannel,
      channelInfo: l10n.timerChannelInfo,
    );
  }
}
