import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

/// Domain-separated stable author id derived from Android's ANDROID_ID
/// (ADR-048). The raw device id is never stored or exported.
String authorIdFromAndroidId(String androidId) {
  final Digest digest = sha256.convert(
    utf8.encode('tastememory:author:v1:${androidId.trim()}'),
  );
  return digest.toString().substring(0, 32);
}

/// Reads the Android ANDROID_ID; implemented in `MainActivity.kt`
/// (`device` channel). Returns `null` when unavailable (tests, non-Android).
abstract class DeviceIdentityGateway {
  Future<String?> androidId();
}

class MethodChannelDeviceIdentity implements DeviceIdentityGateway {
  const MethodChannelDeviceIdentity();

  static const MethodChannel _channel = MethodChannel(
    'com.kirillhod.tastememory/device',
  );

  @override
  Future<String?> androidId() async {
    try {
      final String? value = await _channel.invokeMethod<String>('androidId');
      final String trimmed = value?.trim() ?? '';
      return trimmed.isEmpty ? null : trimmed;
    } on Object {
      // Missing plugin, uninitialized binding, platform error → random fallback.
      return null;
    }
  }
}
