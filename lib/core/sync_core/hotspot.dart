import 'package:flutter/services.dart';

/// SSID/password of the local-only hotspot started on this device.
class HotspotInfo {
  const HotspotInfo({required this.ssid, required this.password});

  final String ssid;
  final String password;
}

class HotspotException implements Exception {
  const HotspotException(this.message);

  final String message;

  @override
  String toString() => 'HotspotException: $message';
}

/// Native LocalOnlyHotspot fallback when the router isolates clients (SPEC §7).
abstract class HotspotService {
  Future<HotspotInfo> start();
  Future<void> stop();
}

class MethodChannelHotspotService implements HotspotService {
  const MethodChannelHotspotService();

  static const MethodChannel _channel = MethodChannel('com.kirillhod.tastememory/hotspot');

  @override
  Future<HotspotInfo> start() async {
    try {
      final Map<Object?, Object?>? map = await _channel.invokeMethod<Map<Object?, Object?>>(
        'startHotspot',
      );
      if (map == null) {
        throw const HotspotException('No hotspot data');
      }
      return HotspotInfo(
        ssid: (map['ssid'] as String?) ?? '',
        password: (map['password'] as String?) ?? '',
      );
    } on MissingPluginException {
      throw const HotspotException('Hotspot is only available on Android');
    } on PlatformException catch (error) {
      throw HotspotException(error.message ?? error.code);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stopHotspot');
    } on MissingPluginException {
      // Other platforms / tests without the native bridge.
    } on PlatformException {
      // Already stopped.
    }
  }
}
