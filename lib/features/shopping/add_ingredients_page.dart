import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../domain/recipe.dart';
import '../../domain/shopping.dart';

/// Chooses which ingredients of a recipe go on the shopping list.
class AddIngredientsPage extends ConsumerStatefulWidget {
  const AddIngredientsPage({required this.recipe, this.portions, super.key});

  final Recipe recipe;
  final double? portions;

  @override
  ConsumerState<AddIngredientsPage> createState() => _AddIngredientsPageState();
}

class _AddIngredientsPageState extends ConsumerState<AddIngredientsPage> {
  late final _chosen = {
    for (final i in widget.recipe.ingredients)
      if (!i.optional) i.id,
  };

  Future<void> _add() async {
    final l10n = context.l10n;
    final items = itemsFor(
      widget.recipe,
      widget.recipe.ingredients.where((i) => _chosen.contains(i.id)),
      context.language,
      portions: widget.portions,
    );
    final done = await context.attempt(
      () => ref.read(shoppingRepositoryProvider).addAll(items),
    );
    if (!done || !mounted) return;
    context.showMessage(l10n.addedToList(items.length));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recipe = widget.recipe;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addToList)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          onPressed: _chosen.isEmpty ? null : _add,
          child: Text(l10n.addCount(_chosen.length)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(l10n.addToListHint),
          ),
          for (final i in recipe.ingredients)
            CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              value: _chosen.contains(i.id),
              onChanged: (on) => setState(
                () => on! ? _chosen.add(i.id) : _chosen.remove(i.id),
              ),
              title: Text(
                [
                  i.name.resolve(context.language, recipe.originalLocale),
                  if (i.optional) '(${l10n.optional})',
                ].join(' '),
              ),
              subtitle: switch (l10n.ingredientAmount(
                i,
                recipe.originalLocale,
                base: recipe.servings,
                wanted: widget.portions,
              )) {
                '' => null,
                final amount => Text(amount),
              },
            ),
        ],
      ),
    );
  }
}
