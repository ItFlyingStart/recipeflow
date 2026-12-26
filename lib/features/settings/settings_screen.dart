import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/section_title.dart';
import '../../data/settings_repository.dart';
import '../../domain/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../backup/backup_section.dart';
import '../import/ai_section.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();

    Future<void> save(
      Future<void> Function(SettingsRepository repository) change,
    ) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await change(ref.read(settingsRepositoryProvider));
      } on Exception {
        messenger.showSnackBar(SnackBar(content: Text(l10n.settingsFailed)));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Language names stay in their own language, so that anyone can find
          // theirs.
          _Choices<String?>(
            title: l10n.settingsLanguage,
            value: settings.languageCode,
            options: [
              (null, l10n.followDevice),
              ('en', 'English'),
              ('nl', 'Nederlands'),
            ],
            onChanged: (code) => save((r) => r.setLanguage(code)),
          ),
          _Choices(
            title: l10n.settingsTheme,
            value: settings.theme,
            options: [
              (ThemeChoice.system, l10n.followDevice),
              (ThemeChoice.light, l10n.themeLight),
              (ThemeChoice.dark, l10n.themeDark),
            ],
            onChanged: (theme) => save((r) => r.setTheme(theme)),
          ),
          _Choices(
            title: l10n.settingsTextSize,
            value: settings.textSize,
            options: [
              (TextSize.device, l10n.followDevice),
              (TextSize.large, l10n.textLarge),
              (TextSize.extraLarge, l10n.textExtraLarge),
            ],
            onChanged: (size) => save((r) => r.setTextSize(size)),
          ),
          const BackupSection(),
          SectionTitle(l10n.importRecipe),
          const AiSection(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Text(l10n.importPrivacy),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.settingsLicences),
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String title;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: value,
    onChanged: (choice) => onChanged(choice as T),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title),
        for (final (option, label) in options)
          RadioListTile<T>(value: option, title: Text(label)),
      ],
    ),
  );
}
