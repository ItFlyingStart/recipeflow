import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../domain/aisles.dart';
import '../../domain/quantity.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_types.dart';
import '../../domain/shopping.dart';

/// Adds an item to the shopping list, or changes [item].
class ItemDialog extends StatefulWidget {
  const ItemDialog({this.item, super.key});

  final ShoppingItem? item;

  @override
  State<ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<ItemDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final TextEditingController _amount;
  late Unit? _unit = widget.item?.unit;
  late Aisle? _aisle = widget.item?.aisle;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final item = widget.item;
    _amount = TextEditingController(
      text: switch (item?.quantity) {
        null => item?.freeText ?? '',
        // Without the separators of "1.440", which would read as 1.44.
        final q when q == q.roundToDouble() => '${q.round()}',
        final q => formatQuantity(q, context.language, unit: item?.unit),
      },
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _done() {
    if (!_form.currentState!.validate()) return;
    final old = widget.item;
    final name = _name.text.trim();
    final quantity = parseQuantity(_amount.text);
    Navigator.pop(
      context,
      ShoppingItem(
        id: old?.id,
        name: name,
        quantity: quantity,
        unit: quantity == null ? null : _unit,
        freeText: quantity == null ? _amount.text.trim() : '',
        aisle: _aisle ?? suggestAisle(LocalText(en: name, nl: name)),
        checked: old?.checked ?? false,
        edited: true,
        recipeId: old?.recipeId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.item == null ? l10n.addItem : l10n.editItem),
      content: Form(
        key: _form,
        child: Column(
          spacing: 16,
          children: [
            TextFormField(
              controller: _name,
              autofocus: widget.item == null,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.itemName),
              validator: (text) =>
                  text!.trim().isEmpty ? l10n.textRequired : null,
            ),
            TextFormField(
              controller: _amount,
              decoration: InputDecoration(labelText: l10n.amount),
              onFieldSubmitted: (_) => _done(),
            ),
            DropdownButtonFormField<Unit?>(
              initialValue: _unit,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.unit),
              items: [
                DropdownMenuItem(child: Text(l10n.noUnit)),
                for (final u in Unit.values)
                  DropdownMenuItem(value: u, child: Text(l10n.unitName(u))),
              ],
              onChanged: (u) => _unit = u,
            ),
            DropdownButtonFormField<Aisle?>(
              initialValue: _aisle,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.aisle),
              items: [
                DropdownMenuItem(child: Text(l10n.automatic)),
                for (final a in Aisle.values)
                  DropdownMenuItem(value: a, child: Text(l10n.aisleName(a))),
              ],
              onChanged: (a) => _aisle = a,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _done,
          child: Text(widget.item == null ? l10n.add : l10n.save),
        ),
      ],
    );
  }
}
