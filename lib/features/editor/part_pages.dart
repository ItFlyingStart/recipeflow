import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../domain/aisles.dart';
import '../../domain/quantity.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_types.dart';
import 'media_editor.dart';

/// Opens a page that edits one part of a recipe. Returns the changed part, or
/// null when the user goes back.
Future<T?> openPart<T>(BuildContext context, Widget page) => Navigator.of(
  context,
).push<T>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => page));

/// The frame of these pages: a form with a Done button.
class _PartPage extends StatefulWidget {
  const _PartPage({
    required this.title,
    required this.onDone,
    required this.children,
  });

  final String title;

  /// Called when all fields are valid.
  final VoidCallback onDone;
  final List<Widget> children;

  @override
  State<_PartPage> createState() => _PartPageState();
}

class _PartPageState extends State<_PartPage> {
  final _form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
      actions: [
        TextButton(
          onPressed: () {
            if (_form.currentState!.validate()) widget.onDone();
          },
          child: Text(context.l10n.done),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final child in widget.children)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: child),
        ],
      ),
    ),
  );
}

/// The text of the other language, shown as a hint while this one is empty.
String? _hint(LocalText text, String language) =>
    text[language == 'en' ? 'nl' : 'en'];

class IngredientPage extends StatefulWidget {
  const IngredientPage({this.ingredient, required this.language, super.key});

  final Ingredient? ingredient;

  /// The language being edited, which can differ from that of the app.
  final String language;

  @override
  State<IngredientPage> createState() => _IngredientPageState();
}

class _IngredientPageState extends State<IngredientPage> {
  late final _result = widget.ingredient == null
      ? Ingredient()
      : Ingredient.fromJson(widget.ingredient!.toJson());
  late final _name = TextEditingController(text: _result.name[widget.language]);
  late final _amount = TextEditingController(
    text: _result.quantity == null
        ? _result.freeText[widget.language]
        : _exact(_result.quantity!),
  );
  late final _notes = TextEditingController(text: _result.notes);

  /// All digits, unlike the rounded amounts elsewhere, unless it is a known
  /// fraction.
  String _exact(double value) {
    final short = formatQuantity(value, 'en').replaceAll(',', '');
    final read = parseQuantity(short);
    if (read != null && (read - value).abs() < 1e-9) {
      return widget.language == 'nl' ? short.replaceAll('.', ',') : short;
    }
    return '$value';
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _done() {
    final amount = _amount.text.trim();
    _result.name[widget.language] = _name.text;
    _result.quantity = parseQuantity(amount);
    if (_result.quantity != null || amount.isEmpty) {
      _result.freeText = LocalText();
    } else {
      _result.freeText[widget.language] = amount;
    }
    if (_result.quantity == null) _result.unit = null;
    final notes = _notes.text.trim();
    _result.notes = notes.isEmpty ? null : notes;
    Navigator.pop(context, _result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggested = suggestAisle(
      LocalText(en: _name.text, nl: _result.name.nl),
    );
    return _PartPage(
      title: widget.ingredient == null
          ? l10n.addIngredient
          : l10n.editIngredient,
      onDone: _done,
      children: [
        TextFormField(
          controller: _name,
          autofocus: widget.ingredient == null,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.ingredientName,
            hintText: _hint(_result.name, widget.language),
          ),
          onChanged: (_) => setState(() {}),
          validator: (text) =>
              text!.trim().isEmpty &&
                  _hint(_result.name, widget.language) == null
              ? l10n.nameRequired
              : null,
        ),
        TextFormField(
          controller: _amount,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.amount,
            hintText:
                _hint(_result.freeText, widget.language) ?? l10n.amountHint,
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (parseQuantity(_amount.text) != null)
          DropdownButtonFormField<Unit?>(
            initialValue: _result.unit,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.unit),
            items: [
              DropdownMenuItem(child: Text(l10n.noUnit)),
              for (final unit in Unit.values)
                DropdownMenuItem(value: unit, child: Text(l10n.unitName(unit))),
            ],
            onChanged: (unit) => _result.unit = unit,
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.optionalIngredient),
          value: _result.optional,
          onChanged: (on) => setState(() => _result.optional = on),
        ),
        TextFormField(
          controller: _notes,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.notes),
        ),
        DropdownButtonFormField<Aisle?>(
          initialValue: _result.aisle,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.aisle),
          items: [
            DropdownMenuItem(
              child: Text(
                l10n.automaticChoice(l10n.aisleName(suggested)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            for (final aisle in Aisle.values)
              DropdownMenuItem(
                value: aisle,
                child: Text(l10n.aisleName(aisle)),
              ),
          ],
          onChanged: (aisle) => _result.aisle = aisle,
        ),
      ],
    );
  }
}

class PrepPage extends StatefulWidget {
  const PrepPage({this.item, required this.language, super.key});

  final PrepItem? item;
  final String language;

  @override
  State<PrepPage> createState() => _PrepPageState();
}

class _PrepPageState extends State<PrepPage> {
  late final _result = widget.item == null
      ? PrepItem()
      : PrepItem.fromJson(widget.item!.toJson());
  late final _text = TextEditingController(text: _result.text[widget.language]);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hint = _hint(_result.text, widget.language);
    return _PartPage(
      title: widget.item == null ? l10n.addPrep : l10n.editPrep,
      onDone: () {
        _result.text[widget.language] = _text.text;
        Navigator.pop(context, _result);
      },
      children: [
        TextFormField(
          controller: _text,
          autofocus: true,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.prepText, hintText: hint),
          validator: (text) =>
              text!.trim().isEmpty && hint == null ? l10n.textRequired : null,
        ),
      ],
    );
  }
}

typedef StepResult = ({RecipeStep step, List<RecipeMedia> media});

class StepPage extends StatefulWidget {
  const StepPage({
    this.step,
    required this.recipe,
    required this.language,
    this.beforePick,
    super.key,
  });

  final RecipeStep? step;
  final Recipe recipe;
  final String language;
  final Future<void> Function()? beforePick;

  @override
  State<StepPage> createState() => _StepPageState();
}

class _StepPageState extends State<StepPage> {
  late final _result = widget.step == null
      ? RecipeStep()
      : RecipeStep.fromJson(widget.step!.toJson());
  late final _media = widget.recipe.mediaOf(_result).toList();
  late final _title = TextEditingController(
    text: _result.title[widget.language],
  );
  late final _instruction = TextEditingController(
    text: _result.instruction[widget.language],
  );
  late final _timer = TextEditingController(
    text: switch (_result.timerSeconds) {
      null => '',
      final seconds when seconds % 60 == 0 => '${seconds ~/ 60}',
      final seconds => formatQuantity(seconds / 60, widget.language),
    },
  );

  @override
  void dispose() {
    _title.dispose();
    _instruction.dispose();
    _timer.dispose();
    super.dispose();
  }

  void _done() {
    _result.title[widget.language] = _title.text;
    _result.instruction[widget.language] = _instruction.text;
    _result.timerSeconds = parseTimerMinutes(_timer.text)?.inSeconds;
    Navigator.pop(context, (step: _result, media: _media));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recipe = widget.recipe;
    final instructionHint = _hint(_result.instruction, widget.language);
    return _PartPage(
      title: widget.step == null ? l10n.addStep : l10n.editStep,
      onDone: _done,
      children: [
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.stepTitle,
            hintText: _hint(_result.title, widget.language),
          ),
        ),
        TextFormField(
          controller: _instruction,
          minLines: 3,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.instruction,
            hintText: instructionHint,
            alignLabelWithHint: true,
          ),
          validator: (text) => text!.trim().isEmpty && instructionHint == null
              ? l10n.textRequired
              : null,
        ),
        TextFormField(
          controller: _timer,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.timerMinutes),
          validator: (text) =>
              text!.trim().isEmpty || parseTimerMinutes(text) != null
              ? null
              : l10n.invalidNumber,
        ),
        MediaEditor(
          media: _media,
          stepId: _result.id,
          onChange: setState,
          beforePick: widget.beforePick,
        ),
        if (recipe.ingredients.isNotEmpty) ...[
          Text(
            l10n.usedIngredients,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final i in recipe.ingredients)
                FilterChip(
                  label: Text(
                    i.name.resolve(widget.language, recipe.originalLocale),
                  ),
                  selected: _result.ingredientIds.contains(i.id),
                  onSelected: (on) => setState(
                    () => on
                        ? _result.ingredientIds.add(i.id)
                        : _result.ingredientIds.remove(i.id),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
