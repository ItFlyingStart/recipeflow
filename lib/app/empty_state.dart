import 'package:material_ui/material_ui.dart';

/// The pictures in assets/scenes/.
enum Scene { cookbook, basket, search, pot }

/// Placeholder for a screen that has no content yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.scene,
    required this.title,
    required this.message,
    this.actions = const [],
    super.key,
  });

  final Scene scene;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            ExcludeSemantics(
              child: Image.asset(
                'assets/scenes/${scene.name}.webp',
                height: 200,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            for (final action in actions) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
