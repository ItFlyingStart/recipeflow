import 'package:material_ui/material_ui.dart';

import '../domain/recipe_types.dart';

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
  const RecipePicture({required this.category, super.key});

  final Category? category;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Center(
          child: Icon(
            categoryIcon(category),
            size: 56,
            color: colors.secondary,
          ),
        ),
      ),
    );
  }
}
