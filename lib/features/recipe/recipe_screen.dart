import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/labels.dart';
import '../../app/media_view.dart';
import '../../app/messages.dart';
import '../../app/open_link.dart';
import '../../app/providers.dart';
import '../../app/recipe_picture.dart';
import '../../app/section_title.dart';
import '../../domain/cooking.dart';
import '../../domain/links.dart';
import '../../domain/quantity.dart';
import '../../domain/recipe.dart';
import '../shopping/add_ingredients_page.dart';

class RecipeScreen extends ConsumerStatefulWidget {
  const RecipeScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends ConsumerState<RecipeScreen> {
  /// Null until the user changes it.
  double? _portions;

  Future<void> _duplicate(Recipe recipe) async {
    final l10n = context.l10n;
    final copy = recipe.withNewIds()..favourite = false;
    for (final language in ['en', 'nl']) {
      if (copy.title[language] case final title?) {
        copy.title[language] = l10n.copyOf(title);
      }
    }
    final done = await context.attempt(
      () => ref.read(recipeRepositoryProvider).save(copy),
    );
    if (!done || !mounted) return;
    context.showMessage(l10n.duplicated);
    context.pushReplacement('/recipe/${copy.id}');
  }

  Future<void> _cook(Recipe recipe) async {
    final l10n = context.l10n;
    final session = await ref.read(cookingRepositoryProvider).active();
    if (!mounted) return;
    if (session?.recipe.id != recipe.id) {
      if (session != null) {
        final other = l10n.titleOf(
          session.recipe.title,
          session.recipe.originalLocale,
        );
        final confirmed = await context.confirm(
          title: l10n.otherSessionTitle,
          message: l10n.otherSessionMessage(other),
          action: l10n.stopAndStart,
        );
        if (!confirmed || !mounted) return;
      }
      final done = await context.attempt(
        () => ref
            .read(cookingServiceProvider)
            .startSession(recipe, portions: _portions ?? recipe.servings),
      );
      if (!done || !mounted) return;
    }
    unawaited(context.push('/cook'));
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await context.confirm(
      title: l10n.deleteRecipeTitle,
      message: l10n.deleteRecipeMessage,
      action: l10n.delete,
    );
    if (!confirmed || !mounted) return;
    final done = await context.attempt(
      () => ref
          .read(cookingServiceProvider)
          .deleteRecipe(
            widget.id,
            () => ref.read(recipeRepositoryProvider).delete(widget.id),
          ),
    );
    if (!done || !mounted) return;
    unawaited(ref.read(mediaCleanUpProvider)());
    context.showMessage(l10n.deleted);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(recipeProvider(widget.id));
    final recipe = value.value;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (recipe != null) ...[
            IconButton(
              tooltip: recipe.favourite
                  ? l10n.removeFavourite
                  : l10n.addFavourite,
              isSelected: recipe.favourite,
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              onPressed: () => context.attempt(
                () => ref
                    .read(recipeRepositoryProvider)
                    .setFavourite(recipe.id, !recipe.favourite),
              ),
            ),
            IconButton(
              tooltip: l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/edit/${recipe.id}'),
            ),
            PopupMenuButton<VoidCallback>(
              tooltip: l10n.moreActions,
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: () => _duplicate(recipe),
                  child: Text(l10n.duplicate),
                ),
                PopupMenuItem(value: _delete, child: Text(l10n.delete)),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: recipe != null && recipe.isCookable
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                onPressed: () => _cook(recipe),
                icon: const Icon(Icons.soup_kitchen_outlined),
                label: Text(
                  ref.watch(sessionProvider).value?.recipe.id == recipe.id
                      ? l10n.resumeCooking
                      : l10n.startCooking,
                ),
              ),
            )
          : null,
      body: AsyncView(
        value: value,
        onRetry: () => ref.invalidate(recipeProvider(widget.id)),
        builder: (recipe) => recipe == null
            ? EmptyState(
                scene: Scene.search,
                title: l10n.noResultsTitle,
                message: l10n.recipeGone,
              )
            : _RecipeView(
                recipe: recipe,
                portions: _portions ?? recipe.servings,
                history:
                    ref.watch(historyProvider(widget.id)).value ?? const [],
                onPortions: (p) => setState(() => _portions = p),
              ),
      ),
    );
  }
}

class _RecipeView extends StatelessWidget {
  const _RecipeView({
    required this.recipe,
    required this.portions,
    required this.history,
    required this.onPortions,
  });

  final Recipe recipe;
  final double? portions;
  final List<CookedMeal> history;
  final ValueChanged<double> onPortions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 840;
      final intro = _intro(context);
      final ingredients = _ingredients(context);
      final method = _method(context);
      return ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: wide
            ? [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [...intro, ...ingredients],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: method,
                      ),
                    ),
                  ],
                ),
              ]
            : [...intro, ...ingredients, ...method],
      );
    },
  );

  String _text(BuildContext context, LocalText text) =>
      text.resolve(context.language, recipe.originalLocale);

  List<Widget> _intro(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final description = _text(context, recipe.description);
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: switch (recipe.cover?.file) {
          final cover? => PhotoTile(
            name: cover,
            missing: CategoryPicture(category: recipe.category),
          ),
          null => ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: CategoryPicture(category: recipe.category),
              ),
            ),
          ),
        },
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Semantics(
          header: true,
          child: Text(
            l10n.titleOf(recipe.title, recipe.originalLocale),
            style: theme.textTheme.headlineLarge,
          ),
        ),
      ),
      if (description.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(description, style: theme.textTheme.bodyLarge),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final (icon, text) in [
              if (recipe.prepMinutes case final minutes?)
                (Icons.content_cut, l10n.prepTime(minutes)),
              if (recipe.cookMinutes case final minutes?)
                (Icons.local_fire_department_outlined, l10n.cookTime(minutes)),
              if (recipe.difficulty case final difficulty?)
                (Icons.signal_cellular_alt, l10n.difficultyName(difficulty)),
              if (recipe.category case final category?)
                (categoryIcon(category), l10n.categoryName(category)),
              if (recipe.cuisine case final cuisine?) (Icons.public, cuisine),
              if (recipe.creator case final creator?)
                (Icons.person_outline, creator),
            ])
              _Fact(icon: icon, text: text),
          ],
        ),
      ),
      if (recipe.sourceUrl case final url?)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
            child: Consumer(
              builder: (context, ref, _) => TextButton.icon(
                onPressed: () => openLink(context, ref, url),
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.source(linkName(url))),
              ),
            ),
          ),
        ),
      if (!recipe.isCookable)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Card(
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.draftHint,
                style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
            ),
          ),
        ),
    ];
  }

  List<Widget> _ingredients(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final base = recipe.servings;
    final wanted = portions;
    return [
      if (recipe.ingredients.isNotEmpty) SectionTitle(l10n.ingredients),
      if (base != null && wanted != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.fewerPortions,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: wanted > 1
                    ? () => onPortions((wanted - 1).ceilToDouble())
                    : null,
              ),
              Flexible(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.portionCount(wanted),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.morePortions,
                icon: const Icon(Icons.add_circle_outline),
                onPressed: wanted < 99
                    ? () => onPortions((wanted + 1).floorToDouble())
                    : null,
              ),
            ],
          ),
        ),
      for (final ingredient in recipe.ingredients)
        IngredientLine(
          ingredient: ingredient,
          recipe: recipe,
          portions: wanted,
        ),
      if (recipe.ingredients.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) =>
                    AddIngredientsPage(recipe: recipe, portions: wanted),
              ),
            ),
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(l10n.addToList),
          ),
        ),
    ];
  }

  List<Widget> _method(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final media = recipe.mediaOf(null).where((m) => !m.isCover);
    return [
      if (media.isNotEmpty) ...[
        SectionTitle(l10n.media),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MediaList(media: media),
        ),
      ],
      if (recipe.prepItems.isNotEmpty) ...[
        SectionTitle(l10n.preparation),
        for (final item in recipe.prepItems)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              '•  ${_text(context, item.text)}',
              style: theme.textTheme.bodyLarge,
            ),
          ),
      ],
      if (recipe.steps.isNotEmpty) SectionTitle(l10n.steps),
      for (final (index, step) in recipe.steps.indexed)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  Text(
                    l10n.stepNumber(index + 1),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  if (!step.title.isEmpty)
                    Text(
                      _text(context, step.title),
                      style: theme.textTheme.titleLarge,
                    ),
                  Text(
                    _text(context, step.instruction),
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (step.timerSeconds case final seconds?)
                    _Fact(
                      icon: Icons.timer_outlined,
                      text: l10n.timer(
                        formatQuantity(seconds / 60, context.language),
                      ),
                    ),
                  if (recipe.mediaOf(step).isNotEmpty)
                    MediaList(media: recipe.mediaOf(step)),
                ],
              ),
            ),
          ),
        ),
      if (history.isNotEmpty) ...[
        SectionTitle(l10n.history),
        for (final meal in history.take(10))
          ListTile(
            leading: const Icon(Icons.event_available_outlined),
            title: Text(DateFormat.yMMMMd(l10n.localeName).format(meal.date)),
            subtitle: meal.rating == null && meal.notes == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (meal.rating case final rating?)
                        Semantics(
                          label: l10n.stars(rating),
                          excludeSemantics: true,
                          child: Text('★' * rating + '☆' * (5 - rating)),
                        ),
                      if (meal.notes case final notes?) Text(notes),
                    ],
                  ),
          ),
      ],
    ];
  }
}

class IngredientLine extends StatelessWidget {
  const IngredientLine({
    required this.ingredient,
    required this.recipe,
    this.portions,
    super.key,
  });

  final Ingredient ingredient;
  final Recipe recipe;
  final double? portions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final amount = l10n.ingredientAmount(
      ingredient,
      recipe.originalLocale,
      base: recipe.servings,
      wanted: portions,
    );
    final name = ingredient.name.resolve(
      context.language,
      recipe.originalLocale,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                amount,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ingredient.optional ? '$name (${l10n.optional})' : name,
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (ingredient.notes case final notes?)
                    Text(
                      notes,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
      Flexible(child: Text(text)),
    ],
  );
}
