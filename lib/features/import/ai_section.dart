import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../services/import_device.dart';

/// Says whether this phone has an AI model of its own, and lets the user
/// download it or, with [onUse], switch it off for one import.
class AiSection extends ConsumerStatefulWidget {
  const AiSection({this.use = true, this.onUse, super.key});

  final bool use;
  final ValueChanged<bool>? onUse;

  @override
  ConsumerState<AiSection> createState() => _AiSectionState();
}

class _AiSectionState extends ConsumerState<AiSection> {
  bool _downloading = false;

  Future<void> _download() async {
    final l10n = context.l10n;
    final sure = await context.confirm(
      title: l10n.aiDownloadTitle,
      message: l10n.aiDownloadMessage,
      action: l10n.download,
    );
    if (!sure || !mounted) return;
    setState(() => _downloading = true);
    await context.attempt(ref.read(importDeviceProvider).downloadAi);
    if (!mounted) return;
    setState(() => _downloading = false);
    ref.invalidate(aiStatusProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = _downloading
        ? AiStatus.downloading
        : ref.watch(aiStatusProvider).value;
    const icon = Icon(Icons.auto_awesome_outlined);
    const padding = EdgeInsets.symmetric(horizontal: 16);
    final onUse = widget.onUse;
    if (status == AiStatus.available && onUse != null) {
      return SwitchListTile(
        contentPadding: padding,
        secondary: icon,
        title: Text(l10n.aiUse),
        subtitle: Text(l10n.aiUseHint),
        value: widget.use,
        onChanged: onUse,
      );
    }
    return ListTile(
      contentPadding: padding,
      leading: icon,
      title: Text(l10n.aiTitle),
      subtitle: Text(switch (status) {
        null => l10n.oneMoment,
        AiStatus.unavailable => l10n.aiUnavailable,
        AiStatus.downloadable => l10n.aiDownloadable,
        AiStatus.downloading => l10n.aiDownloading,
        AiStatus.available => l10n.aiAvailable,
      }),
      trailing: status == AiStatus.downloadable
          ? TextButton(onPressed: _download, child: Text(l10n.download))
          : null,
    );
  }
}
