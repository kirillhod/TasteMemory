import 'dart:async';

/// Grace period before the scanner camera is released after the user leaves
/// the scan tab. Short enough to save battery on weak phones, long enough that
/// a quick peek at another tab does not restart the camera.
const Duration kScannerWakeGrace = Duration(seconds: 12);

/// Decides when the scanner camera should run.
///
/// The camera starts only after the scan tab becomes active for the first time.
/// Leaving the tab keeps the camera warm for [grace] and then asks to sleep
/// (release it). Returning within the grace period cancels the timer, so the
/// camera stays warm without a restart. Going to the background always sleeps
/// immediately; resuming wakes the camera only if the scan tab is active.
class ScannerWakePolicy {
  ScannerWakePolicy({
    required this.grace,
    required this.onWake,
    required this.onSleep,
  });

  final Duration grace;
  final void Function() onWake;
  final void Function() onSleep;

  Timer? _sleepTimer;
  bool _active = false;
  bool _backgrounded = false;
  bool _wanted = false;

  /// Whether the policy currently wants the camera running (active or inside
  /// the post-leave grace period).
  bool get isCameraWanted => _wanted;

  void setActive(bool active) {
    _active = active;
    _apply();
  }

  void setBackgrounded(bool backgrounded) {
    _backgrounded = backgrounded;
    _apply();
  }

  void _apply() {
    _sleepTimer?.cancel();
    _sleepTimer = null;

    if (!_active) {
      if (_backgrounded || !_wanted) {
        _setWanted(false);
      } else {
        _sleepTimer = Timer(grace, () {
          _sleepTimer = null;
          _setWanted(false);
        });
      }
      return;
    }

    if (_backgrounded) {
      _setWanted(false);
      return;
    }

    _setWanted(true);
  }

  void _setWanted(bool wanted) {
    if (_wanted == wanted) {
      return;
    }
    _wanted = wanted;
    if (wanted) {
      onWake();
    } else {
      onSleep();
    }
  }

  void dispose() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
  }
}
