import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/recipe_picture.dart';
import '../../domain/library.dart';
import '../../domain/recipe_types.dart';

/// Recipes as picture cards, two columns or more where space permits.
class SliverRecipeGrid extends StatelessWidget {
  const SliverRecipeGrid({required this.recipes, super.key});

  final List<RecipeSummary> recipes;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        // Larger text needs wider cards.
        final columnWidth = 168 * (scaler.scale(16) / 16).clamp(1.0, 1.8);
        final columns = (constraints.crossAxisExtent / columnWidth)
            .floor()
            .clamp(1, 6);
        final width =
            (constraints.crossAxisExtent - 12 * (columns - 1)) / columns;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: width * 0.7 + scaler.scale(76) + 28,
          ),
          itemCount: recipes.length,
          itemBuilder: (context, index) => RecipeCard(recipes[index]),
        );
      },
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard(this.recipe, {super.key});

  final RecipeSummary recipe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final facts = [
      if (recipe.status == RecipeStatus.draft) l10n.draft,
      if (recipe.minutes case final minutes?) l10n.minutes(minutes),
      if (recipe.difficulty case final difficulty?)
        l10n.difficultyName(difficulty),
    ].join(' · ');
    return Card(
      child: InkWell(
        onTap: () => context.push('/recipe/${recipe.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RecipePicture(category: recipe.category, cover: recipe.cover),
                  if (recipe.favourite)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: theme.colorScheme.surface,
                        child: Icon(
                          Icons.favorite,
                          size: 18,
                          color: theme.colorScheme.primary,
                          semanticLabel: l10n.favourite,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(76) + 28,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Takes the space left over, so that the facts line up.
                    Expanded(
                      child: Text(
                        l10n.titleOf(recipe.title, recipe.originalLocale),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 21,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      facts,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
