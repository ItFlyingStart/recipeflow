import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/app_settings.dart';
import '../features/cooking/timer_alarm.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';
import 'router.dart';
import 'theme.dart';

class RecipeFlowApp extends ConsumerWidget {
  const RecipeFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stored = ref.watch(settingsProvider);
    if (!stored.hasValue && !stored.hasError) {
      // Avoids a flash of the wrong language; looks like the launch screen.
      final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      return ColoredBox(
        color: (dark ? AppTheme.dark : AppTheme.light).colorScheme.surface,
      );
    }
    final settings = stored.value ?? const AppSettings();
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (settings.theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },
      routerConfig: ref.watch(routerProvider),
      locale: switch (settings.languageCode) {
        final code? => Locale(code),
        null => null,
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => _TextSize(
        size: settings.textSize,
        child: _DamagedDataNotice(child: TimerAlarm(child: child!)),
      ),
    );
  }
}

class _TextSize extends StatelessWidget {
  const _TextSize({required this.size, required this.child});

  final TextSize size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final device = MediaQuery.textScalerOf(context);
    const bodySize = 16.0;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: size.scale > device.scale(bodySize) / bodySize
            ? TextScaler.linear(size.scale)
            : device,
      ),
      child: child,
    );
  }
}

/// Tells the user when their recipes could not be read, instead of silently
/// showing an empty cookbook.
class _DamagedDataNotice extends ConsumerStatefulWidget {
  const _DamagedDataNotice({required this.child});

  final Widget child;

  @override
  ConsumerState<_DamagedDataNotice> createState() => _DamagedDataNoticeState();
}

class _DamagedDataNoticeState extends ConsumerState<_DamagedDataNotice> {
  bool _closed = false;

  @override
  Widget build(BuildContext context) {
    if (_closed || !ref.watch(damagedDataProvider)) return widget.child;
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        MaterialBanner(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + 16,
            16,
            8,
          ),
          leading: const Icon(Icons.warning_amber),
          content: Text(l10n.damagedData),
          actions: [
            TextButton(
              onPressed: () => setState(() => _closed = true),
              child: Text(l10n.close),
            ),
          ],
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
