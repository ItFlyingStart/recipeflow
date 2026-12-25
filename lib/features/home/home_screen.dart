import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/add_recipe_button.dart';
import '../../app/async_view.dart';
import '../../app/labels.dart';
import '../../app/providers.dart';
import '../../app/section_title.dart';
import '../../domain/library.dart';
import '../library/recipe_grid.dart';
import 'empty_cookbook.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recipes = ref.watch(summariesProvider);
    final drafts = ref.watch(draftsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      floatingActionButton: recipes.value?.isNotEmpty ?? false
          ? const AddRecipeButton()
          : null,
      body: AsyncView(
        value: recipes,
        onRetry: () => ref.invalidate(summariesProvider),
        builder: (all) {
          if (all.isEmpty && drafts.isEmpty) return const EmptyCookbook();
          List<RecipeSummary> top(LibraryFilter filter, int count) =>
              filter.apply(all, context.language).take(count).toList();
          final favourites = top(
            const LibraryFilter(favourites: true, sort: RecipeSort.lastCooked),
            4,
          );
          final recent = top(const LibraryFilter(sort: RecipeSort.newest), 6);
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: _SessionCard()),
              if (drafts.isNotEmpty) ...[
                _heading(l10n.homeUnfinished),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: drafts.length,
                    itemBuilder: (context, index) {
                      final draft = drafts[index];
                      final recipe = draft.recipe;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            leading: const Icon(Icons.edit_note),
                            title: Text(
                              l10n.titleOf(recipe.title, recipe.originalLocale),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/edit/${recipe.id}'),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              for (final (title, list) in [
                (l10n.homeFavourites, favourites),
                (l10n.homeRecent, recent),
              ])
                if (list.isNotEmpty) ...[
                  _heading(title),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverRecipeGrid(recipes: list),
                  ),
                ],
              const SliverPadding(padding: EdgeInsets.only(bottom: 96)),
            ],
          );
        },
      ),
    );
  }

  Widget _heading(String text) => SliverToBoxAdapter(child: SectionTitle(text));
}

/// Leads back to the recipe being cooked.
class _SessionCard extends ConsumerWidget {
  const _SessionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    if (session == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final recipe = session.recipe;
    final progress = switch (session.step) {
      null => l10n.sessionPreparing,
      final step => l10n.sessionProgress(step + 1, recipe.steps.length),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        color: colors.primaryContainer,
        child: ListTile(
          textColor: colors.onPrimaryContainer,
          iconColor: colors.onPrimaryContainer,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: const Icon(Icons.soup_kitchen_outlined),
          title: Text(l10n.continueCooking),
          subtitle: Text(
            '${l10n.titleOf(recipe.title, recipe.originalLocale)} · $progress',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/cook'),
        ),
      ),
    );
  }
}
