import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/cooking/cooking_screen.dart';
import '../features/editor/editor_screen.dart';
import '../features/home/home_screen.dart';
import '../features/import/import_screen.dart';
import '../features/library/library_screen.dart';
import '../features/recipe/recipe_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shopping/shopping_screen.dart';
import 'shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      // The order matches the destinations in Shell.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Shell(shell: shell),
        branches: [
          for (final (path, screen) in const [
            ('/', HomeScreen()),
            ('/recipes', LibraryScreen()),
            ('/shopping', ShoppingScreen()),
            ('/settings', SettingsScreen()),
          ])
            StatefulShellBranch(
              routes: [
                GoRoute(path: path, builder: (context, state) => screen),
              ],
            ),
        ],
      ),
      GoRoute(
        path: '/recipe/:id',
        builder: (context, state) =>
            RecipeScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/cook',
        // Keeps messages of earlier screens off the large buttons.
        builder: (context, state) =>
            const ScaffoldMessenger(child: CookingScreen()),
      ),
      GoRoute(
        path: '/import',
        builder: (context, state) =>
            ImportScreen(shared: state.extra as String?),
      ),
      GoRoute(path: '/new', builder: (context, state) => const EditorScreen()),
      GoRoute(
        path: '/edit/:id',
        builder: (context, state) =>
            EditorScreen(recipeId: state.pathParameters['id']),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
