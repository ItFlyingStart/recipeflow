import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/providers.dart';
import '../../app/router.dart';

/// Shows finished timers above every screen, and opens the cooking screen when
/// the user taps a notification. Also receives what other apps share.
class TimerAlarm extends ConsumerStatefulWidget {
  const TimerAlarm({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<TimerAlarm> createState() => _TimerAlarmState();
}

class _TimerAlarmState extends ConsumerState<TimerAlarm> {
  late final _service = ref.read(cookingServiceProvider);

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(notificationsProvider).listen(_openCooking));
    unawaited(ref.read(importDeviceProvider).listen(_openImport));
    unawaited(ref.read(startUpProvider)());
  }

  void _openCooking() {
    if (!mounted) return;
    final router = ref.read(routerProvider);
    if (router.state.uri.path != '/cook') unawaited(router.push('/cook'));
  }

  void _openImport(String text) {
    if (!mounted) return;
    unawaited(ref.read(routerProvider).push('/import', extra: text));
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _service.ringing,
    child: widget.child,
    builder: (context, timers, child) {
      final l10n = context.l10n;
      final colors = Theme.of(context).colorScheme;
      return Stack(
        children: [
          child!,
          if (timers.isNotEmpty)
            Positioned(
              left: 12,
              right: 12,
              top: MediaQuery.paddingOf(context).top + 8,
              child: Material(
                color: colors.primary,
                elevation: 6,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final timer in timers)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.timerFinished(timer.label),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: colors.onPrimary),
                          ),
                        ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.onPrimary,
                          foregroundColor: colors.primary,
                        ),
                        onPressed: _service.silence,
                        child: Text(l10n.stopSound),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
