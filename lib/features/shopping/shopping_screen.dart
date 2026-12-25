import 'package:material_ui/material_ui.dart';

import '../../app/empty_state.dart';
import '../../l10n/app_localizations.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shoppingTitle)),
      body: EmptyState(
        icon: Icons.shopping_basket_outlined,
        title: l10n.shoppingEmptyTitle,
        message: l10n.shoppingEmptyMessage,
      ),
    );
  }
}
