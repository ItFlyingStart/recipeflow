import 'package:material_ui/material_ui.dart';

import '../../app/empty_state.dart';
import '../../l10n/app_localizations.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.libraryTitle)),
      body: EmptyState(
        icon: Icons.menu_book_outlined,
        title: l10n.libraryEmptyTitle,
        message: l10n.libraryEmptyMessage,
      ),
    );
  }
}
