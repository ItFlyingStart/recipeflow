import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../app/section_title.dart';
import '../../domain/recipe_types.dart';
import '../../domain/shopping.dart';
import '../../l10n/app_localizations.dart';
import 'item_dialog.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, [
    ShoppingItem? item,
  ]) async {
    final result = await showDialog<ShoppingItem>(
      context: context,
      builder: (_) => ItemDialog(item: item),
    );
    if (result == null || !context.mounted) return;
    await context.attempt(
      () => ref.read(shoppingRepositoryProvider).save(result),
    );
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await context.confirm(
      title: l10n.clearListTitle,
      message: l10n.clearListMessage,
      action: l10n.clearList,
    );
    if (!confirmed || !context.mounted) return;
    await context.attempt(ref.read(shoppingRepositoryProvider).deleteAll);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(shoppingProvider);
    final items = value.value ?? const [];
    final repository = ref.watch(shoppingRepositoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shoppingTitle),
        actions: [
          if (items.any((i) => !i.checked))
            IconButton(
              tooltip: l10n.share,
              icon: const Icon(Icons.share_outlined),
              onPressed: () => context.attempt(
                () => ref.read(shareTextProvider)(shoppingText(items, l10n)),
              ),
            ),
          if (items.isNotEmpty)
            PopupMenuButton<void>(
              tooltip: l10n.moreActions,
              itemBuilder: (_) => [
                if (items.any((i) => i.checked))
                  PopupMenuItem(
                    onTap: () => context.attempt(repository.deleteChecked),
                    child: Text(l10n.removeTicked),
                  ),
                PopupMenuItem(
                  onTap: () => _clear(context, ref),
                  child: Text(l10n.clearList),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        // The other tabs have a button as well.
        heroTag: null,
        onPressed: () => _edit(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.addItem),
      ),
      body: AsyncView(
        value: value,
        onRetry: () => ref.invalidate(shoppingProvider),
        builder: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_basket_outlined,
              title: l10n.shoppingEmptyTitle,
              message: l10n.shoppingEmptyMessage,
            );
          }
          final ticked = items.where((i) => i.checked).toList();
          return ListView(
            // Room for the button.
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final (aisle, items) in byAisle(items)) ...[
                SectionTitle(l10n.aisleName(aisle)),
                for (final item in items)
                  _ItemTile(
                    item: item,
                    onEdit: () => _edit(context, ref, item),
                  ),
              ],
              if (ticked.isNotEmpty) ...[
                SectionTitle(l10n.inTheBasket),
                for (final item in ticked)
                  _ItemTile(
                    item: item,
                    onEdit: () => _edit(context, ref, item),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// What still has to be bought, in the order of the shop.
Iterable<(Aisle, List<ShoppingItem>)> byAisle(List<ShoppingItem> items) sync* {
  for (final aisle in Aisle.values) {
    final here = [
      for (final i in items)
        if (i.aisle == aisle && !i.checked) i,
    ];
    if (here.isNotEmpty) yield (aisle, here);
  }
}

String _line(ShoppingItem item, AppLocalizations l10n) => [
  l10n.amountOf(item.quantity, item.unit, item.freeText),
  item.name,
].where((s) => s.isNotEmpty).join(' ');

/// The list as plain text, to send to somebody.
String shoppingText(List<ShoppingItem> items, AppLocalizations l10n) => [
  l10n.shoppingTitle,
  for (final (aisle, items) in byAisle(items)) ...[
    '',
    l10n.aisleName(aisle),
    for (final item in items) '- ${_line(item, l10n)}',
  ],
].join('\n');

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item, required this.onEdit});

  final ShoppingItem item;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final repository = ref.read(shoppingRepositoryProvider);
    final amount = l10n.amountOf(item.quantity, item.unit, item.freeText);
    return Row(
      children: [
        Expanded(
          child: CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            value: item.checked,
            onChanged: (on) =>
                context.attempt(() => repository.setChecked(item.id, on!)),
            title: Text(
              item.name,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: item.checked ? theme.colorScheme.onSurfaceVariant : null,
                decoration: item.checked ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: amount.isEmpty ? null : Text(amount),
          ),
        ),
        PopupMenuButton<void>(
          tooltip: l10n.actionsFor(item.name),
          itemBuilder: (_) => [
            PopupMenuItem(onTap: onEdit, child: Text(l10n.edit)),
            PopupMenuItem(
              onTap: () => context.attempt(() => repository.delete(item.id)),
              child: Text(l10n.remove),
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
