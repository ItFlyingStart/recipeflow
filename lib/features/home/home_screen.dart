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
