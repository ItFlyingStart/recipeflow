import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/empty_state.dart';
import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../app/section_title.dart';
import '../../data/recipe_repository.dart';
import '../../domain/links.dart';
import '../../domain/quantity.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_types.dart';
import '../import/import_review.dart';
import 'media_editor.dart';
import 'part_pages.dart';

/// Edits a new recipe, or an existing one when [recipeId] is given.
///
/// Works on a copy that is stored while typing, so nothing is lost when
/// Android closes the app. The recipe itself changes only on Save.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({this.recipeId, super.key});

  final String? recipeId;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

enum _Leave { stay, discard, save }

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final _form = GlobalKey<FormState>();
  final _scroll = ScrollController();
  late final RecipeRepository _repository = ref.read(recipeRepositoryProvider);
  late final AppLifecycleListener _lifecycle;
  Recipe? _recipe;
  bool _missing = false;
  bool _isNew = true;
  bool _changed = false;
  bool _saving = false;
  Timer? _autosave;

  /// Language of the texts being edited.
  String _language = 'en';

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _storeDraft);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final language = context.language;
    final id = widget.recipeId;
    Recipe? recipe;
    var restored = false;
    if (id == null) {
      recipe = Recipe(originalLocale: language);
    } else {
      final draft = await _repository.loadDraft(id);
      restored = draft != null;
      _isNew = draft?.isNew ?? false;
      recipe = draft?.recipe ?? await _repository.load(id);
    }
    if (!mounted) return;
    setState(() {
      _recipe = recipe;
      _missing = recipe == null;
      // An imported text is checked in its own language.
      _language = recipe?.needsReview ?? false
          ? recipe!.originalLocale
          : language;
      _changed = restored;
    });
    if (!restored) return;
    if (!recipe!.needsReview) {
      context.showMessage(context.l10n.restoredDraft);
    }
    await _recoverMedia();
  }

  /// Adds the photo or video that was being made when Android closed the app.
  Future<void> _recoverMedia() async {
    final picker = ref.read(mediaPickerProvider);
    final store = ref.read(mediaStoreProvider);
    try {
      final lost = await picker.recoverLost();
      if (lost == null) return;
      final name = lost.isVideo
          ? await store.addVideo(lost.file)
          : await store.addPhoto(lost.file);
      await picker.clearTemporary();
      if (!mounted) return;
      _change(
        () => lost.isVideo
            ? _recipe!.media.add(RecipeMedia(kind: MediaKind.video, file: name))
            : addPhotoTo(_recipe!.media, name),
      );
    } on Exception {
      // The user can simply choose it again.
    }
  }

  /// Stored even without changes, so that there is something to return to when
  /// Android closes the app behind the camera.
  Future<void> _beforePick() async {
    setState(() => _changed = true);
    await _storeDraft();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _autosave?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) {
    setState(() {
      change();
      _changed = true;
    });
    _autosave?.cancel();
    _autosave = Timer(const Duration(milliseconds: 500), _storeDraft);
  }

  Future<void> _storeDraft() async {
    _autosave?.cancel();
    final recipe = _recipe;
    if (recipe == null || !_changed || _saving) return;
    try {
      await _repository.saveDraft(recipe, isNew: _isNew);
    } on Exception {
      // The text is still on screen, and saving will report the problem.
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_form.currentState!.validate()) {
      // The fields that can be wrong are at the top.
      await _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      return;
    }
    _autosave?.cancel();
    setState(() => _saving = true);
    final recipe = _recipe!;
    try {
      await _repository.save(recipe);
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      context.showMessage(context.l10n.saveFailed);
      return;
    }
    if (!mounted) return;
    setState(() => _changed = false);
    unawaited(ref.read(mediaCleanUpProvider)());
    if (_isNew) {
      context.pushReplacement('/recipe/${recipe.id}');
    } else {
      context.pop();
    }
  }

  Future<void> _leave() async {
    _autosave?.cancel();
    final l10n = context.l10n;
    final choice = await showDialog<_Leave>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.unsavedTitle),
        actions: [
          for (final (choice, label) in [
            (_Leave.stay, l10n.keepEditing),
            (_Leave.discard, l10n.discard),
            (_Leave.save, l10n.save),
          ])
            TextButton(
              onPressed: () => Navigator.pop(context, choice),
              child: Text(label),
            ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _Leave.save:
        await _save();
      case _Leave.discard:
        final done = await context.attempt(
          () => _repository.deleteDraft(_recipe!.id),
        );
        if (!done || !mounted) return;
        setState(() => _changed = false);
        unawaited(ref.read(mediaCleanUpProvider)());
        context.pop();
      case _Leave.stay || null:
        await _storeDraft();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recipe = _recipe;
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) unawaited(_leave());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.recipeId == null || _isNew && recipe != null
                ? l10n.newRecipe
                : l10n.editRecipe,
          ),
          actions: [
            if (recipe != null)
              TextButton(
                onPressed: _saving ? null : _save,
                child: Text(l10n.save),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: _missing
            ? EmptyState(
                scene: Scene.search,
                title: l10n.noResultsTitle,
                message: l10n.recipeGone,
              )
            : recipe == null
            ? const Center(child: CircularProgressIndicator())
            : Form(key: _form, child: _fields(recipe)),
      ),
    );
  }

  Widget _fields(Recipe recipe) {
    final l10n = context.l10n;
    String shown(LocalText text) =>
        text.resolve(_language, recipe.originalLocale);
    return SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.only(bottom: 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (recipe.needsReview) ImportReview(recipe: recipe),
              if (widget.recipeId == null && !_changed)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: OutlinedButton.icon(
                    onPressed: () => context.pushReplacement('/import'),
                    icon: const Icon(Icons.content_paste_go),
                    label: Text(l10n.importOption),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Text(l10n.textLanguage),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('English')),
                        ButtonSegment(value: 'nl', label: Text('Nederlands')),
                      ],
                      selected: {_language},
                      onSelectionChanged: (choice) =>
                          setState(() => _language = choice.first),
                    ),
                  ],
                ),
              ),
              SectionTitle(l10n.basics),
              // New fields for each language, as each keeps its own text.
              _Basics(
                key: ValueKey(_language),
                recipe: recipe,
                language: _language,
                onChange: _change,
              ),
              SectionTitle(l10n.media),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MediaEditor(
                  media: recipe.media,
                  onChange: _change,
                  beforePick: _beforePick,
                ),
              ),
              _PartList<Ingredient>(
                title: l10n.ingredients,
                addLabel: l10n.addIngredient,
                parts: recipe.ingredients,
                keyOf: (i) => i.id,
                titleOf: (i) => shown(i.name),
                subtitleOf: (i) => [
                  l10n.ingredientAmount(i, recipe.originalLocale),
                  if (i.optional) l10n.optional,
                ].where((s) => s.isNotEmpty).join(' · '),
                edit: (i) => openPart<Ingredient>(
                  context,
                  IngredientPage(ingredient: i, language: _language),
                ),
                onChange: _change,
                onRemoved: (i) {
                  for (final step in recipe.steps) {
                    step.ingredientIds.remove(i.id);
                  }
                },
              ),
              _PartList<PrepItem>(
                title: l10n.preparation,
                addLabel: l10n.addPrep,
                parts: recipe.prepItems,
                keyOf: (p) => p.id,
                titleOf: (p) => shown(p.text),
                edit: (p) => openPart<PrepItem>(
                  context,
                  PrepPage(item: p, language: _language),
                ),
                onChange: _change,
              ),
              _PartList<RecipeStep>(
                title: l10n.steps,
                addLabel: l10n.addStep,
                parts: recipe.steps,
                keyOf: (s) => s.id,
                titleOf: (s) =>
                    shown(s.title.isEmpty ? s.instruction : s.title),
                subtitleOf: (s) => switch (s.timerSeconds) {
                  null => '',
                  final seconds => l10n.timer(
                    formatQuantity(seconds / 60, l10n.localeName),
                  ),
                },
                numbered: true,
                edit: (s) async {
                  final result = await openPart<StepResult>(
                    context,
                    StepPage(
                      step: s,
                      recipe: recipe,
                      language: _language,
                      beforePick: _beforePick,
                    ),
                  );
                  if (result == null) return null;
                  recipe.media
                    ..removeWhere((m) => m.stepId == result.step.id)
                    ..addAll(result.media);
                  return result.step;
                },
                onChange: _change,
                onRemoved: (s) =>
                    recipe.media.removeWhere((m) => m.stepId == s.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Basics extends StatelessWidget {
  const _Basics({
    required this.recipe,
    required this.language,
    required this.onChange,
    super.key,
  });

  final Recipe recipe;
  final String language;
  final void Function(VoidCallback change) onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final other = language == 'en' ? 'nl' : 'en';
    Widget number(
      String label,
      num? value,
      void Function(double? value) set, {
      bool whole = false,
    }) => TextFormField(
      initialValue: switch (value) {
        null => '',
        // Without the separators of "1.440", which would read as 1.44.
        final v when v == v.roundToDouble() => '${v.round()}',
        final v => formatQuantity(v.toDouble(), language),
      },
      keyboardType: TextInputType.numberWithOptions(decimal: !whole),
      inputFormatters: [
        if (whole) ...[
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
      ],
      decoration: InputDecoration(labelText: label),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (text) => text!.trim().isEmpty || parseQuantity(text) != null
          ? null
          : l10n.invalidNumber,
      onChanged: (text) => onChange(() => set(parseQuantity(text))),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          TextFormField(
            initialValue: recipe.title[language],
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.title,
              hintText: recipe.title[other],
            ),
            validator: (_) => recipe.title.isEmpty ? l10n.titleRequired : null,
            onChanged: (text) => onChange(() => recipe.title[language] = text),
          ),
          TextFormField(
            initialValue: recipe.description[language],
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.description,
              hintText: recipe.description[other],
            ),
            onChanged: (text) =>
                onChange(() => recipe.description[language] = text),
          ),
          DropdownButtonFormField<Category?>(
            initialValue: recipe.category,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.category),
            items: [
              DropdownMenuItem(child: Text(l10n.noUnit)),
              for (final c in Category.values)
                DropdownMenuItem(value: c, child: Text(l10n.categoryName(c))),
            ],
            onChanged: (c) => onChange(() => recipe.category = c),
          ),
          DropdownButtonFormField<Difficulty?>(
            initialValue: recipe.difficulty,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.difficulty),
            items: [
              DropdownMenuItem(child: Text(l10n.noUnit)),
              for (final d in Difficulty.values)
                DropdownMenuItem(value: d, child: Text(l10n.difficultyName(d))),
            ],
            onChanged: (d) => onChange(() => recipe.difficulty = d),
          ),
          TextFormField(
            initialValue: recipe.cuisine,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.cuisine),
            onChanged: (text) => onChange(
              () => recipe.cuisine = text.trim().isEmpty ? null : text.trim(),
            ),
          ),
          number(l10n.servings, recipe.servings, (v) => recipe.servings = v),
          number(
            l10n.prepMinutes,
            recipe.prepMinutes,
            (v) => recipe.prepMinutes = v?.round(),
            whole: true,
          ),
          number(
            l10n.cookMinutes,
            recipe.cookMinutes,
            (v) => recipe.cookMinutes = v?.round(),
            whole: true,
          ),
          TextFormField(
            initialValue: recipe.sourceUrl,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.sourceUrl,
              hintText: 'https://',
            ),
            validator: (text) =>
                text!.trim().isEmpty || parseHttps(text) != null
                ? null
                : l10n.invalidUrl,
            onChanged: (text) => onChange(
              () => recipe.sourceUrl = text.trim().isEmpty ? null : text.trim(),
            ),
          ),
          TextFormField(
            initialValue: recipe.creator,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.creator),
            onChanged: (text) => onChange(
              () => recipe.creator = text.trim().isEmpty ? null : text.trim(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A list of ingredients, steps and so on: tap to edit, drag to reorder.
class _PartList<T extends Object> extends StatelessWidget {
  const _PartList({
    required this.title,
    required this.addLabel,
    required this.parts,
    required this.keyOf,
    required this.titleOf,
    required this.edit,
    required this.onChange,
    this.subtitleOf,
    this.onRemoved,
    this.numbered = false,
    super.key,
  });

  final String title;
  final String addLabel;
  final List<T> parts;
  final String Function(T part) keyOf;
  final String Function(T part) titleOf;
  final String Function(T part)? subtitleOf;
  final Future<T?> Function(T? part) edit;
  final void Function(VoidCallback change) onChange;
  final void Function(T part)? onRemoved;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: parts.length,
          onReorderItem: (from, to) =>
              onChange(() => parts.insert(to, parts.removeAt(from))),
          itemBuilder: (context, index) {
            final part = parts[index];
            final subtitle = subtitleOf?.call(part) ?? '';
            final name = titleOf(part);
            return Padding(
              key: ValueKey(keyOf(part)),
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.only(left: 16),
                  title: Text(
                    numbered ? '${index + 1}. $name' : name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: subtitle.isEmpty ? null : Text(subtitle),
                  onTap: () async {
                    final changed = await edit(part);
                    if (changed != null) {
                      onChange(() => parts[index] = changed);
                    }
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: '${l10n.delete}: $name',
                        icon: const Icon(Icons.close),
                        onPressed: () => onChange(() {
                          parts.removeAt(index);
                          onRemoved?.call(part);
                        }),
                      ),
                      ReorderableDragStartListener(
                        index: index,
                        child: Tooltip(
                          message: l10n.reorder,
                          child: const SizedBox.square(
                            dimension: 48,
                            child: Icon(Icons.drag_handle),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            onPressed: () async {
              final added = await edit(null);
              if (added != null) onChange(() => parts.add(added));
            },
            icon: const Icon(Icons.add),
            label: Text(addLabel),
          ),
        ),
      ],
    );
  }
}
