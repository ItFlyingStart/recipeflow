import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/media_view.dart';
import '../../app/messages.dart';
import '../../app/providers.dart';
import '../../domain/links.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_types.dart';
import '../../services/media_store.dart';

/// Adds a photo to [media]. The first photo of a recipe becomes its cover.
void addPhotoTo(List<RecipeMedia> media, String file, {String? stepId}) =>
    media.add(
      RecipeMedia(
        kind: MediaKind.photo,
        file: file,
        stepId: stepId,
        isCover: stepId == null && !media.any((m) => m.isCover),
      ),
    );

enum _Source { takePhoto, choosePhoto, recordVideo, chooseVideo, link }

/// The photos, videos and links of a recipe, or of one step.
class MediaEditor extends ConsumerStatefulWidget {
  const MediaEditor({
    required this.media,
    required this.onChange,
    this.stepId,
    this.beforePick,
    super.key,
  });

  /// Changed in place, inside [onChange]. May hold media of other owners.
  final List<RecipeMedia> media;
  final void Function(VoidCallback change) onChange;

  /// Null for the media of the recipe as a whole.
  final String? stepId;

  /// Runs before another app opens, during which Android may close this one.
  final Future<void> Function()? beforePick;

  @override
  ConsumerState<MediaEditor> createState() => _MediaEditorState();
}

class _MediaEditorState extends ConsumerState<MediaEditor> {
  bool _busy = false;

  Future<void> _add() async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<_Source>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final (source, icon, label) in [
                (
                  _Source.takePhoto,
                  Icons.photo_camera_outlined,
                  l10n.takePhoto,
                ),
                (
                  _Source.choosePhoto,
                  Icons.photo_library_outlined,
                  l10n.choosePhoto,
                ),
                (
                  _Source.recordVideo,
                  Icons.videocam_outlined,
                  l10n.recordVideo,
                ),
                (
                  _Source.chooseVideo,
                  Icons.video_library_outlined,
                  l10n.chooseVideo,
                ),
                (_Source.link, Icons.link, l10n.addLink),
              ])
                ListTile(
                  leading: Icon(icon),
                  title: Text(label),
                  onTap: () => Navigator.pop(context, source),
                ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;
    if (source == _Source.link) {
      final url = await showDialog<String>(
        context: context,
        builder: (_) => const _LinkDialog(),
      );
      if (url == null || !mounted) return;
      widget.onChange(
        () => widget.media.add(
          RecipeMedia(kind: MediaKind.link, url: url, stepId: widget.stepId),
        ),
      );
      return;
    }
    await _addFile(source);
  }

  Future<void> _addFile(_Source source) async {
    final l10n = context.l10n;
    final picker = ref.read(mediaPickerProvider);
    final store = ref.read(mediaStoreProvider);
    try {
      await widget.beforePick?.call();
      final isPhoto =
          source == _Source.takePhoto || source == _Source.choosePhoto;
      final camera =
          source == _Source.takePhoto || source == _Source.recordVideo;
      final File? picked = isPhoto
          ? await picker.photo(camera: camera)
          : await picker.video(camera: camera);
      if (picked == null || !mounted) return;
      if (!isPhoto) {
        final size = await picked.length();
        if (!mounted) return;
        if (size > MediaStore.largeVideo &&
            !await context.confirm(
              title: l10n.largeVideoTitle,
              message: l10n.largeVideoMessage(size ~/ (1024 * 1024)),
              action: l10n.add,
            )) {
          return;
        }
      }
      setState(() => _busy = true);
      final name = isPhoto
          ? await store.addPhoto(picked)
          : await store.addVideo(picked);
      if (!mounted) return;
      widget.onChange(
        () => isPhoto
            ? addPhotoTo(widget.media, name, stepId: widget.stepId)
            : widget.media.add(
                RecipeMedia(
                  kind: MediaKind.video,
                  file: name,
                  stepId: widget.stepId,
                ),
              ),
      );
    } on Exception {
      if (mounted) context.showMessage(l10n.mediaFailed);
    } finally {
      await picker.clearTemporary();
      if (mounted) setState(() => _busy = false);
    }
  }

  void _remove(RecipeMedia item) => widget.onChange(() {
    widget.media.remove(item);
    if (!item.isCover) return;
    widget.media
            .where((m) => m.kind == MediaKind.photo && m.stepId == null)
            .firstOrNull
            ?.isCover =
        true;
  });

  void _makeCover(RecipeMedia item) => widget.onChange(() {
    for (final m in widget.media) {
      m.isCover = m == item;
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final own = widget.media.where((m) => m.stepId == widget.stepId).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final item in own)
          Card(
            key: ValueKey(item.id),
            child: ListTile(
              contentPadding: const EdgeInsets.only(left: 16, right: 4),
              leading: SizedBox.square(
                dimension: 48,
                child: item.kind == MediaKind.photo
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: StoredPhoto(
                          name: item.file!,
                          missing: const Icon(Icons.broken_image_outlined),
                        ),
                      )
                    : Icon(
                        item.kind == MediaKind.video
                            ? Icons.videocam_outlined
                            : Icons.link,
                      ),
              ),
              title: Text(switch (item.kind) {
                MediaKind.photo => l10n.photo,
                MediaKind.video => l10n.video,
                MediaKind.link => linkName(item.url!),
              }),
              subtitle: item.isCover ? Text(l10n.coverPhoto) : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.kind == MediaKind.photo &&
                      item.stepId == null &&
                      !item.isCover)
                    IconButton(
                      tooltip: l10n.useAsCover,
                      icon: const Icon(Icons.wallpaper),
                      onPressed: () => _makeCover(item),
                    ),
                  IconButton(
                    tooltip: l10n.remove,
                    icon: const Icon(Icons.close),
                    onPressed: () => _remove(item),
                  ),
                ],
              ),
            ),
          ),
        if (_busy) const LinearProgressIndicator(),
        OutlinedButton.icon(
          onPressed: _busy ? null : _add,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(l10n.addMedia),
        ),
      ],
    );
  }
}

class _LinkDialog extends StatefulWidget {
  const _LinkDialog();

  @override
  State<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<_LinkDialog> {
  final _form = GlobalKey<FormState>();
  final _url = TextEditingController();

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  void _done() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _url.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.addLink),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _url,
          autofocus: true,
          autocorrect: false,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://'),
          validator: (text) =>
              parseHttps(text!) == null ? l10n.invalidUrl : null,
          onFieldSubmitted: (_) => _done(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _done, child: Text(l10n.add)),
      ],
    );
  }
}
