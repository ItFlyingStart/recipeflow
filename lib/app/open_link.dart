import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/links.dart';
import 'labels.dart';

/// Opens a link in another app and returns whether that worked. Replaced by a
/// fake in tests.
final linkOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Opens [url], or offers to copy it when no app can.
Future<void> openLink(BuildContext context, WidgetRef ref, String url) async {
  final uri = parseHttps(url);
  var opened = false;
  if (uri != null) {
    try {
      opened = await ref.read(linkOpenerProvider)(uri);
    } on PlatformException {
      // Handled below.
    }
  }
  if (opened || !context.mounted) return;
  final l10n = context.l10n;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.linkFailed),
        action: SnackBarAction(
          label: l10n.copy,
          onPressed: () => Clipboard.setData(ClipboardData(text: url)),
        ),
      ),
    );
}
