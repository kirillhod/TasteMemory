import 'package:flutter/services.dart';

/// Native bridge implemented in `MainActivity.kt`.
const MethodChannel startupChannel = MethodChannel(
  'com.kirillhod.mytaste/startup',
);

/// Milliseconds from Android process start to "now" (the moment the camera
/// reported that it is running).
///
/// Returns `null` when the native side is not available (widget tests, other
/// platforms); callers fall back to the Dart-side stopwatch.
Future<int?> readProcessWarmupMs() async {
  try {
    return await startupChannel.invokeMethod<int>('warmupLatencyMs');
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}
