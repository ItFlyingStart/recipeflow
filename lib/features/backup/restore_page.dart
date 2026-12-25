import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../app/section_title.dart';
import '../../data/backup_repository.dart';
import '../../services/backup_service.dart';
import 'backup_section.dart';

/// Shows what is in a checked backup and asks how to restore it.
class RestorePage extends ConsumerStatefulWidget {
  const RestorePage({required this.backup, super.key});

  final PreparedBackup backup;

  @override
  ConsumerState<RestorePage> createState() => _RestorePageState();
}

class _RestorePageState extends ConsumerState<RestorePage> {
  bool _merge = true;
  ConflictChoice _conflicts = ConflictChoice.keepMine;

  Future<void> _restore() async {
    final l10n = context.l10n;
    if (!_merge) {
      final confirmed = await context.confirm(
        title: l10n.replaceTitle,
        message: l10n.replaceMessage,
        action: l10n.replaceAll,
      );
      if (!confirmed || !mounted) return;
    }
    final service = ref.read(backupServiceProvider);
    final cleanUp = ref.read(mediaCleanUpProvider);
    try {
      await withProgress(
        context,
        l10n.restoreBusy,
        () => _merge
            ? service.merge(
                widget.backup,
                conflicts: _conflicts,
                copyTitle: l10n.copyOf,
              )
            : service.replace(widget.backup),
      );
    } on Exception {
      if (!mounted) return;
      context.showMessage(l10n.restoreFailed);
      Navigator.pop(context);
      return;
    }
    unawaited(cleanUp());
    if (!mounted) return;
    context.showMessage(l10n.restoreDone);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final backup = widget.backup;
    final contents = backup.contents;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.restore)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(onPressed: _restore, child: Text(l10n.restore)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      l10n.backupFrom(
                        DateFormat.yMMMMd(l10n.localeName)
                            .add_Hm()
                            .format(contents.createdAt),
                      ),
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(l10n.recipeCount(contents.recipes.length)),
                    Text(
                      l10n.mediaCount(
                        contents.media.length - contents.missingMedia.length,
                      ),
                    ),
                    if (contents.missingMedia.isNotEmpty)
                      Text(l10n.missingCount(contents.missingMedia.length)),
                  ],
                ),
              ),
            ),
          ),
          SectionTitle(l10n.restoreHow),
          RadioGroup<bool>(
            groupValue: _merge,
            onChanged: (merge) => setState(() => _merge = merge!),
            child: Column(
              children: [
                RadioListTile(
                  value: true,
                  title: Text(l10n.mergeOption),
                  subtitle: Text(l10n.mergeHint),
                ),
                RadioListTile(
                  value: false,
                  title: Text(l10n.replaceOption),
                  subtitle: Text(l10n.replaceHint),
                ),
              ],
            ),
          ),
          if (_merge && backup.conflicts > 0) ...[
            SectionTitle(l10n.conflicts(backup.conflicts)),
            RadioGroup<ConflictChoice>(
              groupValue: _conflicts,
              onChanged: (choice) => setState(() => _conflicts = choice!),
              child: Column(
                children: [
                  for (final (choice, label) in [
                    (ConflictChoice.keepMine, l10n.keepMine),
                    (ConflictChoice.useBackup, l10n.useBackup),
                    (ConflictChoice.keepBoth, l10n.keepBoth),
                  ])
                    RadioListTile(value: choice, title: Text(label)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
