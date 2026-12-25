import 'dart:async';

import 'package:video_player/video_player.dart';

/// The sound of a finished timer while the app is open.
abstract interface class Bell {
  Future<void> ring();
  Future<void> stop();
}

/// Uses the video player, which plays sounds as well, so that the app needs no
/// second media package.
class SoundBell implements Bell {
  static const _longest = Duration(minutes: 1);

  VideoPlayerController? _player;
  Timer? _limit;

  @override
  Future<void> ring() async {
    await stop();
    final player = _player = VideoPlayerController.asset(
      'assets/sounds/timer_bell.ogg',
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _limit = Timer(_longest, stop);
    try {
      await player.initialize();
      await player.setLooping(true);
      if (player == _player) await player.play();
    } on Exception {
      // The message on screen still shows that the time is up.
    }
  }

  @override
  Future<void> stop() async {
    _limit?.cancel();
    final player = _player;
    _player = null;
    await player?.dispose();
  }
}
