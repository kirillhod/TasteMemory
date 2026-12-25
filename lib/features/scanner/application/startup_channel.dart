import 'package:flutter/services.dart';

/// Native bridge implemented in `MainActivity.kt`.
const MethodChannel startupChannel = MethodChannel(
  'com.kirillhod.tastememory/startup',
);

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
