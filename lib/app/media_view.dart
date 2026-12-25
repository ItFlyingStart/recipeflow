import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../domain/cooking.dart';
import '../domain/links.dart';
import '../domain/recipe.dart';
import '../domain/recipe_types.dart';
import 'labels.dart';
import 'open_link.dart';
import 'providers.dart';

/// A stored photo, decoded no larger than it is shown. Shows [missing] when
/// the file is gone or damaged.
class StoredPhoto extends ConsumerWidget {
  const StoredPhoto({
    required this.name,
    required this.missing,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String name;
  final Widget missing;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LayoutBuilder(
    builder: (context, box) => Image.file(
      ref.watch(mediaStoreProvider).file(name),
      fit: fit,
      width: box.maxWidth,
      height: box.maxHeight.isFinite ? box.maxHeight : null,
      cacheWidth: (box.maxWidth * MediaQuery.devicePixelRatioOf(context))
          .ceil()
          .clamp(1, 1600),
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => missing,
    ),
  );
}

/// Photos, videos and links below each other, to view or open.
class MediaList extends StatelessWidget {
  const MediaList({required this.media, super.key});

  final Iterable<RecipeMedia> media;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final item in media)
        item.kind == MediaKind.photo
            ? PhotoTile(name: item.file!)
            : _MediaTile(media: item),
    ],
  );
}

/// A photo that opens full screen.
class PhotoTile extends StatelessWidget {
  const PhotoTile({required this.name, this.missing, super.key});

  final String name;
  final Widget? missing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.photo,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Stack(
            fit: StackFit.expand,
            children: [
              StoredPhoto(name: name, missing: missing ?? const _Missing()),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PhotoPage(name: name),
                    ),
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

class _Missing extends StatelessWidget {
  const _Missing();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              spacing: 8,
              children: [
                Icon(Icons.broken_image_outlined, color: colors.onSurface),
                Text(
                  context.l10n.fileMissing,
                  style: TextStyle(color: colors.onSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A video or link.
class _MediaTile extends ConsumerWidget {
  const _MediaTile({required this.media});

  final RecipeMedia media;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isVideo = media.kind == MediaKind.video;
    return Card(
      child: ListTile(
        leading: Icon(isVideo ? Icons.play_circle_outline : Icons.open_in_new),
        title: Text(isVideo ? l10n.video : linkName(media.url!)),
        subtitle: isVideo
            ? null
            : Text(media.url!, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: () => isVideo
            ? Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute<void>(
                  builder: (_) => VideoPage(name: media.file!),
                ),
              )
            : openLink(context, ref, media.url!),
      ),
    );
  }
}

/// One photo on the whole screen, to zoom in on.
class PhotoPage extends StatelessWidget {
  const PhotoPage({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) => _ViewerPage(
    child: Semantics(
      label: context.l10n.photo,
      image: true,
      child: InteractiveViewer(
        maxScale: 5,
        child: SizedBox.expand(
          child: StoredPhoto(
            name: name,
            fit: BoxFit.contain,
            missing: const Center(child: _ViewerMessage()),
          ),
        ),
      ),
    ),
  );
}

class _ViewerPage extends StatelessWidget {
  const _ViewerPage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
    ),
    body: SafeArea(child: child),
  );
}

class _ViewerMessage extends StatelessWidget {
  const _ViewerMessage();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Text(
      context.l10n.fileMissing,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white),
    ),
  );
}

class VideoPage extends ConsumerStatefulWidget {
  const VideoPage({required this.name, super.key});

  final String name;

  @override
  ConsumerState<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends ConsumerState<VideoPage> {
  late final _video = VideoPlayerController.file(
    ref.read(mediaStoreProvider).file(widget.name),
  );
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      await _video.initialize();
      await _video.play();
    } on Object {
      // The player reports a missing or unknown file in several ways.
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    unawaited(_video.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ViewerPage(
      child: _failed
          ? const Center(child: _ViewerMessage())
          : ValueListenableBuilder(
              valueListenable: _video,
              builder: (context, video, _) {
                if (!video.isInitialized) {
                  return const Center(child: CircularProgressIndicator());
                }
                final length = video.duration.inMilliseconds;
                return Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: video.aspectRatio,
                          child: VideoPlayer(_video),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          color: Colors.white,
                          iconSize: 36,
                          tooltip: video.isPlaying ? l10n.pause : l10n.play,
                          icon: Icon(
                            video.isPlaying ? Icons.pause : Icons.play_arrow,
                          ),
                          onPressed: video.isPlaying
                              ? _video.pause
                              : _video.play,
                        ),
                        Expanded(
                          child: Slider(
                            max: length.toDouble(),
                            value: video.position.inMilliseconds
                                .clamp(0, length)
                                .toDouble(),
                            semanticFormatterCallback: (value) => formatClock(
                              Duration(milliseconds: value.round()),
                            ),
                            onChanged: (value) => _video.seekTo(
                              Duration(milliseconds: value.round()),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: Text(
                            formatClock(video.duration),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
    );
  }
}
