import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../domain/cooking.dart';
import '../../domain/quantity.dart';
import '../../domain/recipe_types.dart';

/// All timers of the session, with a button for the timer of this step.
class TimerPanel extends ConsumerWidget {
  const TimerPanel({
    required this.session,
    this.stepLabel = '',
    this.stepLength,
    super.key,
  });

  final CookingSession session;

  /// Name and length of the timer that belongs to the current step.
  final String stepLabel;
  final Duration? stepLength;

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    String label,
    Duration length,
  ) async {
    final l10n = context.l10n;
    final service = ref.read(cookingServiceProvider);
    final notifications = ref.read(notificationsProvider);
    final started = await context.attempt(
      () => service.start(session, label, length, l10n),
    );
    if (!started || !context.mounted) return;
    // Asked at this moment, because only now is it clear what it is for.
    if (!await notifications.requestPermission()) {
      if (context.mounted) context.showMessage(l10n.noNotifications);
      return;
    }
    // The first planning may have failed without permission.
    await service.reschedule(session.recipe, l10n);
    if (await notifications.isExact()) return;
    if (await ref.read(settingsRepositoryProvider).checkExactExplained()) {
      return;
    }
    if (!context.mounted) return;
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.exactTitle),
        content: Text(l10n.exactMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.notNow),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.openSettings),
          ),
        ],
      ),
    );
    if (open != true) return;
    await notifications.requestExact();
    await service.reschedule(session.recipe, l10n);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final timers = ref.watch(timersProvider).value ?? const [];
    final length = stepLength;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final timer in timers)
          TimerTile(timer: timer, session: session, key: ValueKey(timer.id)),
        if (length != null)
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 60)),
            onPressed: () => _start(context, ref, stepLabel, length),
            icon: const Icon(Icons.timer_outlined),
            label: Text(l10n.startTimer(formatClock(length))),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () async {
              final timer = await showDialog<(String, Duration)>(
                context: context,
                builder: (context) => _NewTimer(stepLabel: stepLabel),
              );
              if (timer == null || !context.mounted) return;
              await _start(context, ref, timer.$1, timer.$2);
            },
            icon: const Icon(Icons.add),
            label: Text(l10n.addTimer),
          ),
        ),
      ],
    );
  }
}

class TimerTile extends ConsumerStatefulWidget {
  const TimerTile({required this.timer, required this.session, super.key});

  final CookingTimer timer;
  final CookingSession session;

  @override
  ConsumerState<TimerTile> createState() => _TimerTileState();
}

class _TimerTileState extends ConsumerState<TimerTile> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (widget.timer.status != TimerStatus.paused) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final service = ref.read(cookingServiceProvider);
    final timer = widget.timer;
    final left = timer.remaining(clock.now());
    final done = timer.status == TimerStatus.finished || left <= Duration.zero;
    final paused = timer.status == TimerStatus.paused;
    final colors = theme.colorScheme;
    return Card(
      color: done ? colors.primaryContainer : colors.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(timer.label, style: theme.textTheme.bodyMedium),
                    Text(
                      done ? l10n.timerDone : formatClock(left),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        // Digits of equal width, so the time does not jump.
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (done || paused)
                      Text(
                        paused
                            ? l10n.timerPaused
                            : l10n.timerOverdue(formatClock(left)),
                        style: theme.textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ),
            if (!done)
              IconButton(
                iconSize: 32,
                tooltip: paused
                    ? l10n.resumeTimer(timer.label)
                    : l10n.pauseTimer(timer.label),
                icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                onPressed: () => context.attempt(
                  () => paused
                      ? service.resume(timer, widget.session.recipe, l10n)
                      : service.pause(timer),
                ),
              ),
            IconButton(
              iconSize: 28,
              tooltip: l10n.removeTimer(timer.label),
              icon: const Icon(Icons.close),
              onPressed: () => context.attempt(() => service.remove(timer)),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewTimer extends StatefulWidget {
  const _NewTimer({required this.stepLabel});

  final String stepLabel;

  @override
  State<_NewTimer> createState() => _NewTimerState();
}

class _NewTimerState extends State<_NewTimer> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.stepLabel);
  final _minutes = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _start() {
    if (!_form.currentState!.validate()) return;
    final name = _name.text.trim();
    Navigator.pop(context, (
      name.isEmpty ? context.l10n.timers : name,
      parseTimerMinutes(_minutes.text)!,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.addTimer),
      content: Form(
        key: _form,
        child: Column(
          spacing: 16,
          children: [
            TextFormField(
              controller: _minutes,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.timerLength),
              validator: (text) =>
                  parseTimerMinutes(text!) == null ? l10n.invalidNumber : null,
            ),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.timerName),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _start, child: Text(l10n.add)),
      ],
    );
  }
}
