import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/providers.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_types.dart';

/// Above the editor for an imported recipe: what is still unknown, and the
/// original text to compare with.
class ImportReview extends ConsumerWidget {
  const ImportReview({required this.recipe, super.key});

  final Recipe recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;
    final source = switch (ref.watch(importSourceProvider)) {
      final source? when source.recipeId == recipe.id => source,
      _ => null,
    };
    String name(Ingredient i) =>
        i.name.resolve(recipe.originalLocale, recipe.originalLocale);
    final noAmount = [
      for (final i in recipe.ingredients)
        if (i.quantity == null && i.freeText.isEmpty) name(i),
    ];
    final doubtful = [
      for (final (n, s) in recipe.steps.indexed)
        if (source?.doubtful.contains(s.id) ?? false) n + 1,
    ];
    final unknown = [
      if (recipe.title.isEmpty) l10n.titleUnknown,
      if (recipe.servings == null) l10n.servingsUnknown,
      if (recipe.totalMinutes == null) l10n.timesUnknown,
      if (recipe.ingredients.isEmpty) l10n.ingredientsUnknown,
      if (noAmount.isNotEmpty) l10n.amountsUnknown(noAmount.join(', ')),
      if (recipe.steps.isEmpty) l10n.stepsUnknown,
      if (doubtful.isNotEmpty) l10n.stepsDoubtful(doubtful.join(', ')),
    ];
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: color),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                l10n.reviewTitle,
                style: theme.textTheme.titleMedium?.copyWith(color: color),
              ),
              Text(
                recipe.importMethod == ImportMethod.chatAi
                    ? l10n.reviewChatAi
                    : l10n.reviewMessage,
              ),
              for (final line in unknown)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    ExcludeSemantics(
                      child: Icon(Icons.help_outline, size: 20, color: color),
                    ),
                    Expanded(child: Text(line)),
                  ],
                ),
              if (source != null && source.text.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: color),
                    onPressed: () => _showSource(context, source.text),
                    child: Text(l10n.showSource),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSource(BuildContext context, String text) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.95,
          builder: (context, scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            children: [SelectableText(text)],
          ),
        ),
      );
}
