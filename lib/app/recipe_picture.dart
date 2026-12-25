import 'package:material_ui/material_ui.dart';

import '../domain/recipe_types.dart';
import 'media_view.dart';

IconData categoryIcon(Category? category) => switch (category) {
  Category.breakfast => Icons.free_breakfast_outlined,
  Category.lunch => Icons.lunch_dining_outlined,
  Category.soup => Icons.soup_kitchen_outlined,
  Category.salad => Icons.eco_outlined,
  Category.side => Icons.rice_bowl_outlined,
  Category.dessert => Icons.icecream_outlined,
  Category.baking => Icons.cake_outlined,
  Category.snack => Icons.cookie_outlined,
  Category.drink => Icons.local_bar_outlined,
  Category.dinner || null => Icons.dinner_dining_outlined,
};

/// The cover of a recipe, or a quiet placeholder.
class RecipePicture extends StatelessWidget {
  const RecipePicture({required this.category, required this.cover, super.key});

  final Category? category;

  /// Name of the photo, if there is one.
  final String? cover;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: switch (cover) {
      null => CategoryPicture(category: category),
      final name => StoredPhoto(
        name: name,
        missing: CategoryPicture(category: category),
      ),
    },
  );
}

class CategoryPicture extends StatelessWidget {
  const CategoryPicture({required this.category, super.key});

  final Category? category;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: FractionallySizedBox(
          heightFactor: 0.8,
          child: Image.asset(
            'assets/categories/${(category ?? Category.dinner).name}.webp',
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
