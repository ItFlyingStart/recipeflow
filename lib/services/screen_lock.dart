import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on while cooking.
class ScreenLock {
  Future<void> keepOn(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } on Exception {
      // The screen then switches off as usual, which is no reason to stop.
    }
  }
}
