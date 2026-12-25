import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/labels.dart';
import '../../app/media_view.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../domain/cooking.dart';
import '../../domain/recipe.dart';
import '../../services/screen_lock.dart';
import '../recipe/recipe_screen.dart';
import 'timer_panel.dart';

/// The recipe being cooked: first the preparation list, then step by step.
/// Every change is stored at once, so leaving is always safe.
class CookingScreen extends ConsumerStatefulWidget {
  const CookingScreen({super.key});

  @override
  ConsumerState<CookingScreen> createState() => _CookingScreenState();
}

class _CookingScreenState extends ConsumerState<CookingScreen> {
  late final ScreenLock _screenLock = ref.read(screenLockProvider);

  /// Keeps the last session on screen while the finish page closes.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_screenLock.keepOn(true));
  }

  @override
  void dispose() {
    unawaited(_screenLock.keepOn(false));
    super.dispose();
  }

  Future<void> _stop(CookingSession session) async {
    final l10n = context.l10n;
    final confirmed = await context.confirm(
      title: l10n.stopCookingTitle,
      message: l10n.stopCookingMessage,
      action: l10n.stopCooking,
    );
    if (!confirmed || !mounted) return;
    await _end(() => ref.read(cookingServiceProvider).stopSession(session));
  }

  Future<void> _finish(CookingSession session) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute<({int? rating, String? notes})>(
        fullscreenDialog: true,
        builder: (_) => const FinishPage(),
      ),
    );
    if (result == null || !mounted) return;
    await _end(
      () => ref
          .read(cookingServiceProvider)
          .completeSession(session, rating: result.rating, notes: result.notes),
    );
  }

  Future<void> _end(Future<void> Function() action) async {
    _leaving = true;
    final done = await context.attempt(action);
    if (!mounted) return;
    if (done) {
      _close();
    } else {
      setState(() => _leaving = false);
    }
  }

  void _close() => context.canPop() ? context.pop() : context.go('/');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(sessionProvider);
    final session = value.value;
    return Scaffold(
      appBar: AppBar(
        title: session == null
            ? null
            : Text(
                l10n.titleOf(
                  session.recipe.title,
                  session.recipe.originalLocale,
                ),
              ),
        actions: [
          if (session != null)
            PopupMenuButton<void>(
              tooltip: l10n.moreActions,
              itemBuilder: (context) => [
                PopupMenuItem(
                  onTap: () => _stop(session),
                  child: Text(l10n.stopCooking),
                ),
              ],
            ),
        ],
      ),
      body: AsyncView(
        value: value,
        onRetry: () => ref.invalidate(sessionProvider),
        builder: (session) {
          if (session == null) {
            return _leaving
                ? const SizedBox.shrink()
                : EmptyState(
                    icon: Icons.soup_kitchen_outlined,
                    title: l10n.noSession,
                    message: '',
                    actions: [
                      OutlinedButton(
                        onPressed: () => context.go('/'),
                        child: Text(l10n.backHome),
                      ),
                    ],
                  );
          }
          Future<void> goTo(int? step) => context.attempt(
            () => ref.read(cookingRepositoryProvider).setStep(session.id, step),
          );
          return session.step == null
              ? _Preparation(session: session, onStart: () => goTo(0))
              : _Step(
                  // A new step starts at the top.
                  key: ValueKey(session.step),
                  session: session,
                  index: session.step!,
                  onStep: goTo,
                  onFinish: () => _finish(session),
                );
        },
      ),
    );
  }
}

/// Large buttons at the bottom, usable with one wet hand.
class _BottomButtons extends StatelessWidget {
  const _BottomButtons({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      filledButtonTheme: FilledButtonThemeData(style: _large(context)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: _large(context)),
    ),
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.all(12),
        child: Row(
          spacing: 12,
          children: [for (final child in children) Expanded(child: child)],
        ),
      ),
    ),
  );

  ButtonStyle _large(BuildContext context) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, 64)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    textStyle: WidgetStatePropertyAll(
      Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18),
    ),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

class _Preparation extends ConsumerWidget {
  const _Preparation({required this.session, required this.onStart});

  final CookingSession session;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final recipe = session.recipe;
    final language = context.language;
    final tasks = [
      for (final p in recipe.prepItems)
        (p.id, p.text.resolve(language, recipe.originalLocale)),
    ];
    final ingredients = [
      for (final i in recipe.ingredients)
        (
          i.id,
          [
            l10n.ingredientAmount(
              i,
              recipe.originalLocale,
              base: recipe.servings,
              wanted: session.portions,
            ),
            i.name.resolve(language, recipe.originalLocale),
            if (i.optional) '(${l10n.optional})',
          ].where((s) => s.isNotEmpty).join(' '),
        ),
    ];
    final total = tasks.length + ingredients.length;
    final done = [
      ...tasks,
      ...ingredients,
    ].where((line) => session.checked.contains(line.$1)).length;
    Widget line((String, String) item) => CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(item.$2, style: theme.textTheme.bodyLarge),
      value: session.checked.contains(item.$1),
      onChanged: (on) => context.attempt(
        () => ref
            .read(cookingRepositoryProvider)
            .setChecked(session.id, item.$1, on!),
      ),
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.preparation,
                        style: theme.textTheme.headlineLarge,
                      ),
                    ),
                    if (total > 0) ...[
                      Text(l10n.readyCount(done, total)),
                      ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: done / total,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              for (final task in tasks) line(task),
              if (ingredients.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    l10n.checkIngredients,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              for (final ingredient in ingredients) line(ingredient),
            ],
          ),
        ),
        _BottomButtons(
          children: [
            FilledButton(onPressed: onStart, child: Text(l10n.startSteps)),
          ],
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.session,
    required this.index,
    required this.onStep,
    required this.onFinish,
    super.key,
  });

  final CookingSession session;
  final int index;
  final ValueChanged<int?> onStep;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final recipe = session.recipe;
    final step = recipe.steps[index];
    final last = index == recipe.steps.length - 1;
    String text(LocalText text) =>
        text.resolve(context.language, recipe.originalLocale);
    final label = step.title.isEmpty
        ? l10n.stepNumber(index + 1)
        : text(step.title);

    final instruction = [
      if (!step.title.isEmpty)
        Semantics(
          header: true,
          child: Text(label, style: theme.textTheme.headlineLarge),
        ),
      Text(
        text(step.instruction),
        style: theme.textTheme.bodyLarge?.copyWith(fontSize: 22, height: 1.45),
      ),
    ];
    final tools = [
      if (recipe.mediaOf(step).isNotEmpty)
        MediaList(media: recipe.mediaOf(step)),
      if (step.ingredientIds.isNotEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                for (final ingredient in recipe.ingredientsOf(step))
                  IngredientLine(
                    ingredient: ingredient,
                    recipe: recipe,
                    portions: session.portions,
                  ),
              ],
            ),
          ),
        ),
      TimerPanel(
        session: session,
        stepLabel: label,
        stepLength: switch (step.timerSeconds) {
          null => null,
          final seconds => Duration(seconds: seconds),
        },
      ),
    ];
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: children,
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                l10n.sessionProgress(index + 1, recipe.steps.length),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
              ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: (index + 1) / recipe.steps.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: box.maxWidth >= 700
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 24,
                      children: [
                        Expanded(flex: 3, child: column(instruction)),
                        Expanded(flex: 2, child: column(tools)),
                      ],
                    )
                  : column([...instruction, ...tools]),
            ),
          ),
        ),
        _BottomButtons(
          children: [
            OutlinedButton(
              onPressed: () => onStep(index == 0 ? null : index - 1),
              child: Text(
                index == 0 ? l10n.backToPreparation : l10n.previousStep,
                textAlign: TextAlign.center,
              ),
            ),
            FilledButton(
              onPressed: last ? onFinish : () => onStep(index + 1),
              child: Text(
                last ? l10n.finish : l10n.nextStep,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Asks how it went. Returns null when the user goes back to cooking.
class FinishPage extends ConsumerStatefulWidget {
  const FinishPage({super.key});

  @override
  ConsumerState<FinishPage> createState() => _FinishPageState();
}

class _FinishPageState extends ConsumerState<FinishPage> {
  final _notes = TextEditingController();
  int? _rating;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasTimers = ref.watch(timersProvider).value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.finishTitle, style: theme.textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text(l10n.finishMessage, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          Wrap(
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  iconSize: 36,
                  tooltip: l10n.stars(star),
                  isSelected: star <= (_rating ?? 0),
                  icon: const Icon(Icons.star_border),
                  selectedIcon: const Icon(Icons.star),
                  // Tapping the same star again takes the rating away.
                  onPressed: () =>
                      setState(() => _rating = star == _rating ? null : star),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.cookingNotes),
          ),
          if (hasTimers) ...[
            const SizedBox(height: 16),
            Text(l10n.finishTimers),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              final notes = _notes.text.trim();
              Navigator.pop(context, (
                rating: _rating,
                notes: notes.isEmpty ? null : notes,
              ));
            },
            child: Text(l10n.saveAndClose),
          ),
        ],
      ),
    );
  }
}
