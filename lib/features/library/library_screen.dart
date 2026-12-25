import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/add_recipe_button.dart';
import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/labels.dart';
import '../../app/providers.dart';
import '../../domain/library.dart';
import '../../domain/recipe_types.dart';
import '../home/empty_cookbook.dart';
import 'recipe_grid.dart';

const _timeLimits = [15, 30, 45, 60];

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _query = TextEditingController();
  LibraryFilter _filter = const LibraryFilter();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _change({
    bool? favourites,
    Category? Function()? category,
    String? Function()? cuisine,
    int? Function()? maxMinutes,
    Difficulty? Function()? difficulty,
    RecipeSort? sort,
  }) => setState(() {
    _filter = LibraryFilter(
      query: _query.text,
      favourites: favourites ?? _filter.favourites,
      category: category == null ? _filter.category : category(),
      cuisine: cuisine == null ? _filter.cuisine : cuisine(),
      maxMinutes: maxMinutes == null ? _filter.maxMinutes : maxMinutes(),
      difficulty: difficulty == null ? _filter.difficulty : difficulty(),
      sort: sort ?? _filter.sort,
    );
  });

  void _clear() {
    _query.clear();
    setState(() => _filter = LibraryFilter(sort: _filter.sort));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recipes = ref.watch(summariesProvider);
    final hasRecipes = recipes.value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.libraryTitle),
        actions: [
          if (hasRecipes)
            PopupMenuButton<RecipeSort>(
              tooltip: l10n.sort,
              icon: const Icon(Icons.sort),
              initialValue: _filter.sort,
              onSelected: (sort) => _change(sort: sort),
              itemBuilder: (context) => [
                for (final (sort, name) in [
                  (RecipeSort.name, l10n.sortName),
                  (RecipeSort.newest, l10n.sortNewest),
                  (RecipeSort.lastCooked, l10n.sortLastCooked),
                ])
                  CheckedPopupMenuItem(
                    value: sort,
                    checked: sort == _filter.sort,
                    child: Text(name),
                  ),
              ],
            ),
        ],
      ),
      floatingActionButton: hasRecipes ? const AddRecipeButton() : null,
      body: AsyncView(
        value: recipes,
        onRetry: () => ref.invalidate(summariesProvider),
        builder: (all) => all.isEmpty ? const EmptyCookbook() : _list(all),
      ),
    );
  }

  Widget _list(List<RecipeSummary> all) {
    final l10n = context.l10n;
    final found = _filter.apply(all, context.language);
    final cuisines = {for (final r in all) ?r.cuisine}.toList()..sort();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverToBoxAdapter(
            child: TextField(
              controller: _query,
              onChanged: (_) => _change(),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearSearch,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _query.clear();
                          _change();
                        },
                      ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              spacing: 8,
              children: [
                FilterChip(
                  label: Text(l10n.homeFavourites),
                  selected: _filter.favourites,
                  onSelected: (on) => _change(favourites: on),
                ),
                _FilterMenu(
                  name: l10n.category,
                  value: _filter.category,
                  options: [
                    for (final c in Category.values)
                      if (all.any((r) => r.category == c))
                        (c, l10n.categoryName(c)),
                  ],
                  onChanged: (c) => _change(category: () => c),
                ),
                _FilterMenu(
                  name: l10n.filterTime,
                  value: _filter.maxMinutes,
                  options: [
                    for (final minutes in _timeLimits)
                      (minutes, l10n.upToMinutes(minutes)),
                  ],
                  onChanged: (m) => _change(maxMinutes: () => m),
                ),
                _FilterMenu(
                  name: l10n.difficulty,
                  value: _filter.difficulty,
                  options: [
                    for (final d in Difficulty.values)
                      (d, l10n.difficultyName(d)),
                  ],
                  onChanged: (d) => _change(difficulty: () => d),
                ),
                if (cuisines.isNotEmpty)
                  _FilterMenu(
                    name: l10n.cuisine,
                    value: _filter.cuisine,
                    options: [for (final c in cuisines) (c, c)],
                    onChanged: (c) => _change(cuisine: () => c),
                  ),
              ],
            ),
          ),
        ),
        if (found.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.search_off,
              title: l10n.noResultsTitle,
              message: l10n.noResultsMessage,
              actions: [
                OutlinedButton(
                  onPressed: _clear,
                  child: Text(l10n.clearFilters),
                ),
              ],
            ),
          )
        else
          SliverPadding(
            // Leaves the last card free of the button.
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            sliver: SliverRecipeGrid(recipes: found),
          ),
      ],
    );
  }
}

/// A chip that opens a list of choices; the first one removes the filter.
class _FilterMenu<T extends Object> extends StatelessWidget {
  const _FilterMenu({
    required this.name,
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String name;
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(
        onPressed: () => onChanged(null),
        child: Text(context.l10n.anyOption),
      ),
      for (final (option, label) in options)
        MenuItemButton(
          onPressed: () => onChanged(option),
          leadingIcon: Icon(option == value ? Icons.check : null),
          child: Text(label),
        ),
    ],
    builder: (context, menu, _) {
      final chosen = options.where((o) => o.$1 == value).firstOrNull;
      return FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(chosen == null ? name : chosen.$2),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
        selected: chosen != null,
        onSelected: (_) => menu.isOpen ? menu.close() : menu.open(),
      );
    },
  );
}
