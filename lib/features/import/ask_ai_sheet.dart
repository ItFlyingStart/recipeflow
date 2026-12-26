import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../domain/import/chat_answer.dart';

/// Makes a question for an AI in another app. The app itself sends nothing.
/// Closes with true once the question is copied.
class AskAiSheet extends ConsumerStatefulWidget {
  const AskAiSheet({required this.request, super.key});

  final String request;

  @override
  ConsumerState<AskAiSheet> createState() => _AskAiSheetState();
}

class _AskAiSheetState extends ConsumerState<AskAiSheet> {
  final _form = GlobalKey<FormState>();
  late final _request = TextEditingController(text: widget.request);

  @override
  void dispose() {
    _request.dispose();
    super.dispose();
  }

  String? _prompt() => _form.currentState!.validate()
      ? chatPrompt(_request.text, language: context.language)
      : null;

  Future<void> _copy() async {
    final prompt = _prompt();
    if (prompt == null) return;
    final copied = await context.attempt(
      () => Clipboard.setData(ClipboardData(text: prompt)),
    );
    if (copied && mounted) Navigator.pop(context, true);
  }

  Future<void> _share() async {
    final prompt = _prompt();
    if (prompt == null) return;
    await context.attempt(() => ref.read(shareTextProvider)(prompt));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.askAi, style: theme.textTheme.titleLarge),
            ),
            Text(l10n.askAiIntro),
            TextFormField(
              controller: _request,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.askAiRequest,
                hintText: l10n.askAiHint,
                hintMaxLines: 3,
                alignLabelWithHint: true,
              ),
              validator: (text) =>
                  text!.trim().isEmpty ? l10n.askAiEmpty : null,
            ),
            Text(l10n.askAiPrivacy, style: theme.textTheme.bodySmall),
            FilledButton.icon(
              onPressed: _copy,
              icon: const Icon(Icons.copy),
              label: Text(l10n.askAiCopy),
            ),
            OutlinedButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share_outlined),
              label: Text(l10n.share),
            ),
          ],
        ),
      ),
    );
  }
}
