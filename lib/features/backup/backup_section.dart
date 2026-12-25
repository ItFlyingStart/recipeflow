import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../app/section_title.dart';
import '../../data/backup_format.dart';
import '../../services/backup_service.dart';
import 'restore_page.dart';

/// Shows [text] and blocks the app while [action] runs.
Future<T> withProgress<T>(
  BuildContext context,
  String text,
  Future<T> Function() action,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          spacing: 24,
          children: [
            const CircularProgressIndicator(),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    ),
  );
  navigator.push(route).ignore();
  try {
    return await action();
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}

/// The part of the settings about backups.
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await context.confirm(
      title: l10n.backupMake,
      message: l10n.backupWarning,
      action: l10n.continueLabel,
    );
    if (!confirmed || !context.mounted) return;
    try {
      final missing = await withProgress(
        context,
        l10n.backupBusy,
        ref.read(backupServiceProvider).export,
      );
      if (missing == null || !context.mounted) return;
      context.showMessage(
        missing == 0 ? l10n.backupDone : l10n.backupDoneMissing(missing),
      );
    } on Exception {
      if (context.mounted) context.showMessage(l10n.backupFailed);
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final PreparedBackup? backup;
    try {
      backup = await withProgress(
        context,
        l10n.restoreChecking,
        ref.read(backupServiceProvider).pick,
      );
    } on Exception catch (e) {
      if (!context.mounted) return;
      context.showMessage(switch (e) {
        NewerBackupException() => l10n.restoreNewer,
        InvalidBackupException() => l10n.restoreInvalid,
        FileSystemException() => l10n.restoreNoSpace,
        _ => l10n.actionFailed,
      });
      return;
    }
    if (backup == null || !context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => RestorePage(backup: backup!),
      ),
    );
    await ref.read(backupServiceProvider).discard();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.backup),
        ListTile(
          leading: const Icon(Icons.save_alt),
          title: Text(l10n.backupMake),
          subtitle: Text(l10n.backupHint),
          onTap: () => _export(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.settings_backup_restore),
          title: Text(l10n.restore),
          onTap: () => _restore(context, ref),
        ),
      ],
    );
  }
}
