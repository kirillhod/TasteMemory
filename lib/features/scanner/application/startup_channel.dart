import 'package:flutter/services.dart';

/// Native bridge implemented in `MainActivity.kt`.
const MethodChannel startupChannel = MethodChannel(
  'com.kirillhod.tastememory/startup',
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

/// IANA name of the device time zone (e.g. `Europe/Moscow`) for scheduling the
/// evening reminder at local wall-clock time.
Future<String?> readTimeZoneName() async {
  try {
    return await startupChannel.invokeMethod<String>('timeZoneName');
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}
