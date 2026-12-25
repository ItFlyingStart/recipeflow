import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/empty_state.dart';
import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../data/samples.dart';

/// Shown until the first recipe is saved.
class EmptyCookbook extends ConsumerStatefulWidget {
  const EmptyCookbook({super.key});

  @override
  ConsumerState<EmptyCookbook> createState() => _EmptyCookbookState();
}

class _EmptyCookbookState extends ConsumerState<EmptyCookbook> {
  bool _busy = false;

  Future<void> _addSamples() async {
    setState(() => _busy = true);
    await context.attempt(
      () => addSamples(
        ref.read(recipeRepositoryProvider),
        ref.read(mediaStoreProvider),
        DefaultAssetBundle.of(context),
      ),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyState(
      scene: Scene.cookbook,
      title: l10n.homeEmptyTitle,
      message: l10n.homeEmptyMessage,
      actions: [
        FilledButton.icon(
          onPressed: () => context.push('/new'),
          icon: const Icon(Icons.add),
          label: Text(l10n.addRecipe),
        ),
        OutlinedButton(
          onPressed: _busy ? null : _addSamples,
          child: Text(l10n.addSamples),
        ),
      ],
    );
  }
}
