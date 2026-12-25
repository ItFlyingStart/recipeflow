import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'labels.dart';

class AddRecipeButton extends StatelessWidget {
  const AddRecipeButton({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    // Two tabs have this button at the same time, so it cannot take part in
    // page transitions.
    heroTag: null,
    onPressed: () => context.push('/new'),
    icon: const Icon(Icons.add),
    label: Text(context.l10n.addRecipe),
  );
}
