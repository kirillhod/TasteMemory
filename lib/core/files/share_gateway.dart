import 'package:flutter/services.dart';

/// Native system share sheet (`Intent.ACTION_SEND` text).
abstract class ShareGateway {
  Future<void> shareText({required String text, String? subject});
}

class MethodChannelShareGateway implements ShareGateway {
  const MethodChannelShareGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.kirillhod.tastememory/share',
  );

  @override
  Future<void> shareText({required String text, String? subject}) async {
    try {
      await _channel.invokeMethod<Object?>('shareText', <String, Object?>{
        'text': text,
        'subject': subject,
      });
    } on MissingPluginException {
      // Non-Android platforms without the channel: nothing to open.
      throw const ShareUnavailableException();
    } on PlatformException catch (error) {
      throw ShareUnavailableException(error.message);
    }
  }
}

class ShareUnavailableException implements Exception {
  const ShareUnavailableException([this.message]);

  final String? message;

  @override
  String toString() => 'ShareUnavailableException($message)';
}
