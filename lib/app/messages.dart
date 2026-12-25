import 'package:material_ui/material_ui.dart';

import 'labels.dart';

extension Messages on BuildContext {
  void showMessage(String text) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Runs [action] and tells the user when it fails. Returns whether it worked.
  Future<bool> attempt(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Exception {
      if (mounted) showMessage(l10n.actionFailed);
      return false;
    }
  }

  Future<bool> confirm({
    required String title,
    required String message,
    required String action,
  }) async =>
      await showDialog<bool>(
        context: this,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}
