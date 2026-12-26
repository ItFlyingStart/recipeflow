import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../domain/import/ai_answer.dart';
import '../../domain/import/chat_answer.dart';
import '../../domain/import/recipe_text.dart';
import '../../domain/import/transcript.dart';
import '../../domain/links.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_types.dart';
import '../../services/import_device.dart';
import 'ai_section.dart';
import 'ask_ai_sheet.dart';

/// Turns a text, a photo or subtitles into a first version of a recipe, which
/// then opens in the editor for the user to check. Nothing leaves the phone.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({this.shared, super.key});

  /// What another app shared: a recipe, a link, or both.
  final String? shared;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  final _link = TextEditingController();
  final _creator = TextEditingController();
  late final ImportDevice _device = ref.read(importDeviceProvider);
  bool _fromPhoto = false;
  bool _useAi = true;

  /// What the app is busy with, if anything.
  String? _busy;

  /// Goes up when the user cancels, so that late results are ignored.
  int _run = 0;

  @override
  void initState() {
    super.initState();
    final shared = widget.shared?.trim() ?? '';
    final links = isChatAnswer(shared)
        ? const <Match>[]
        : RegExp(r'https://\S+').allMatches(shared).toList();
    if (links.length == 1) _link.text = links.single[0]!;
    // A shared link often comes with only the title of the page.
    if (links.isEmpty || shared.length - links.first[0]!.length > 200) {
      _text.text = shared;
    }
    for (final field in [_text, _link]) {
      field.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    if (_busy != null) unawaited(_device.cancelAi());
    _text.dispose();
    _link.dispose();
    _creator.dispose();
    super.dispose();
  }

  void _cancel() {
    unawaited(_device.cancelAi());
    setState(() {
      _run++;
      _busy = null;
    });
  }

  Future<void> _photo({required bool camera}) async {
    final l10n = context.l10n;
    final picker = ref.read(mediaPickerProvider);
    final run = ++_run;
    ScaffoldMessenger.of(context).clearSnackBars();
    File? photo;
    final picked = await context.attempt(
      () async => photo = await picker.photo(camera: camera),
    );
    if (!mounted || !picked || photo == null) return;
    setState(() => _busy = l10n.readingPhoto);
    var text = '';
    var failed = false;
    try {
      text = await _device.readPhoto(photo!);
    } on Exception {
      failed = true;
    }
    await picker.clearTemporary();
    if (!mounted || run != _run) return;
    setState(() => _busy = null);
    if (failed || text.trim().isEmpty) {
      context.showMessage(failed ? l10n.photoNotRead : l10n.noTextInPhoto);
      return;
    }
    _fromPhoto = true;
    // A recipe may take several photos.
    final before = _text.text.trim();
    _text.text = before.isEmpty ? text : '$before\n$text';
  }

  Future<void> _file() async {
    final l10n = context.l10n;
    try {
      final text = await _device.pickTextFile();
      if (text == null || !mounted) return;
      _text.text = text;
    } on Exception {
      if (mounted) context.showMessage(l10n.notATextFile);
    }
  }

  Future<void> _askAi() async {
    final text = _text.text;
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => AskAiSheet(request: isChatAnswer(text) ? '' : text),
    );
    if ((done ?? false) && mounted) context.showMessage(context.l10n.askAiNext);
  }

  Future<void> _askAboutVideo(String id) => context.attempt(
    () => ref.read(shareTextProvider)(
      videoPrompt(youtubeUrl(id), language: context.language),
    ),
  );

  Future<void> _paste() async {
    final l10n = context.l10n;
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim();
    if (!mounted) return;
    if (text == null || text.isEmpty) {
      context.showMessage(l10n.nothingCopied);
      return;
    }
    ScaffoldMessenger.of(context).clearSnackBars();
    // An answer replaces the text that it was made from.
    final before = isChatAnswer(text) ? '' : _text.text.trim();
    _text.text = before.isEmpty ? text : '$before\n$text';
  }

  Future<void> _continue() async {
    final l10n = context.l10n;
    final language = context.language;
    if (!_form.currentState!.validate()) return;
    final text = _text.text.trim();
    final link = _link.text.trim();
    if (text.isEmpty && link.isEmpty) {
      context.showMessage(l10n.nothingToImport);
      return;
    }
    final run = ++_run;
    final video = youtubeId(link);
    List<Recipe>? written;
    if (isChatAnswer(text)) {
      try {
        written = parseChatAnswer(text, language: language);
      } on FormatException {
        context.showMessage(l10n.chatAnswerIncomplete);
        return;
      }
    }
    final parts = written == null ? parseTranscript(text) : null;
    final source = parts?.map((p) => p.text).join(' ') ?? text;

    AiAnswer? answer;
    final ready = ref.read(aiStatusProvider).value == AiStatus.available;
    if (_useAi && ready && written == null && source.isNotEmpty) {
      if (source.length > maxAiLength) {
        context.showMessage(l10n.tooLongForAi);
      } else {
        setState(() => _busy = l10n.aiWorking);
        try {
          answer = parseAiAnswer(
            await _device.askAi(aiPrompt(source)),
            source: source,
            language: language,
          );
        } on Exception {
          if (mounted && run == _run) context.showMessage(l10n.aiFailed);
        }
        if (!mounted || run != _run) return;
      }
    }

    final recipes =
        written ??
        answer?.recipes ??
        switch (parts) {
          final parts? => [
            readTranscript(parts, language: language, videoId: video),
          ],
          null when text.isEmpty => [Recipe(originalLocale: language)],
          null => readRecipes(text, language: language),
        };
    final recipe = recipes.length == 1
        ? recipes.single
        : await _choose(recipes);
    if (recipe == null || !mounted) {
      if (mounted) setState(() => _busy = null);
      return;
    }
    recipe
      // What the user filled in goes before what an AI wrote.
      ..sourceUrl = video != null
          ? youtubeUrl(video)
          : (link.isEmpty ? recipe.sourceUrl : link)
      ..creator = _creator.text.trim().isEmpty
          ? recipe.creator
          : _creator.text.trim()
      ..importMethod = written != null
          ? ImportMethod.chatAi
          : answer != null
          ? ImportMethod.localAi
          : parts != null
          ? ImportMethod.transcript
          : text.isEmpty
          ? ImportMethod.link
          : _fromPhoto
          ? ImportMethod.photo
          : ImportMethod.text;
    setState(() => _busy = l10n.oneMoment);
    final stored = await context.attempt(
      () => ref.read(recipeRepositoryProvider).saveDraft(recipe, isNew: true),
    );
    if (!mounted) return;
    setState(() => _busy = null);
    if (!stored) return;
    ref
        .read(importSourceProvider.notifier)
        .set(
          ImportSource(
            recipeId: recipe.id,
            // The answer of an AI says no more than the recipe itself.
            text: written != null ? '' : source,
            doubtful: answer?.doubtful ?? const {},
          ),
        );
    context.pushReplacement('/edit/${recipe.id}');
  }

  Future<Recipe?> _choose(List<Recipe> recipes) => showDialog<Recipe>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(context.l10n.chooseRecipe),
      children: [
        for (final (n, r) in recipes.indexed)
          SimpleDialogOption(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            onPressed: () => Navigator.pop(context, r),
            child: Text(
              r.title.isEmpty
                  ? context.l10n.recipeNumber(n + 1)
                  : r.title.resolve(r.originalLocale, r.originalLocale),
            ),
          ),
      ],
    ),
  );

  Future<void> _leave() async {
    final l10n = context.l10n;
    final sure = await context.confirm(
      title: l10n.stopImport,
      message: l10n.stopImportMessage,
      action: l10n.discard,
    );
    if (!sure || !mounted) return;
    _text.clear();
    _link.clear();
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final busy = _busy;
    return PopScope(
      canPop: busy == null && _text.text.trim().isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        busy == null ? unawaited(_leave()) : _cancel();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.importRecipe)),
        // Always in reach: a long text takes over the scrolling.
        bottomNavigationBar: busy != null
            ? null
            : SafeArea(
                minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _continue,
                        child: Text(l10n.importContinue),
                      ),
                    ),
                  ),
                ),
              ),
        body: busy != null
            ? _Busy(text: busy, onCancel: _cancel)
            : Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [
                            Text(
                              l10n.importIntro,
                              style: theme.textTheme.bodyLarge,
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final (icon, label, action) in [
                                  (Icons.content_paste, l10n.paste, _paste),
                                  (
                                    Icons.photo_camera_outlined,
                                    l10n.takePhoto,
                                    () => _photo(camera: true),
                                  ),
                                  (
                                    Icons.photo_outlined,
                                    l10n.choosePhoto,
                                    () => _photo(camera: false),
                                  ),
                                  (
                                    Icons.subtitles_outlined,
                                    l10n.chooseSubtitles,
                                    _file,
                                  ),
                                  (Icons.forum_outlined, l10n.askAi, _askAi),
                                ])
                                  OutlinedButton.icon(
                                    onPressed: action,
                                    icon: Icon(icon),
                                    label: Text(label),
                                  ),
                              ],
                            ),
                            TextFormField(
                              controller: _text,
                              minLines: 6,
                              maxLines: 14,
                              maxLength: maxImportLength,
                              buildCounter: (
                                _, {
                                required currentLength,
                                required isFocused,
                                required maxLength,
                              }) => null,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                labelText: l10n.recipeText,
                                alignLabelWithHint: true,
                              ),
                            ),
                            TextFormField(
                              controller: _link,
                              keyboardType: TextInputType.url,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: l10n.sourceUrl,
                                hintText: 'https://',
                              ),
                              validator: (text) =>
                                  text!.trim().isEmpty ||
                                      parseHttps(text) != null
                                  ? null
                                  : l10n.invalidUrl,
                            ),
                            if (youtubeId(_link.text) case final id?)
                              Card(
                                color: theme.colorScheme.secondaryContainer,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 12,
                                    children: [
                                      Text(
                                        l10n.youtubeHint,
                                        style: TextStyle(
                                          color: theme
                                              .colorScheme
                                              .onSecondaryContainer,
                                        ),
                                      ),
                                      FilledButton.icon(
                                        onPressed: () => _askAboutVideo(id),
                                        icon: const Icon(Icons.forum_outlined),
                                        label: Text(l10n.askAboutVideo),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            TextFormField(
                              controller: _creator,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: l10n.creator,
                              ),
                            ),
                            AiSection(
                              use: _useAi,
                              onUse: (use) => setState(() => _useAi = use),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Busy extends StatelessWidget {
  const _Busy({required this.text, required this.onCancel});

  final String text;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        spacing: 24,
        children: [
          const CircularProgressIndicator(),
          Semantics(
            liveRegion: true,
            child: Text(text, textAlign: TextAlign.center),
          ),
          OutlinedButton(onPressed: onCancel, child: Text(context.l10n.cancel)),
        ],
      ),
    ),
  );
}
