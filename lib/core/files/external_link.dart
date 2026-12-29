import 'package:flutter/services.dart';

/// Opens an external http(s) URL in the system browser (`Intent.ACTION_VIEW`).
abstract class ExternalLinkGateway {
  Future<void> openUrl(String url);
}

class MethodChannelExternalLinkGateway implements ExternalLinkGateway {
  const MethodChannelExternalLinkGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.kirillhod.tastememory/links',
  );

  @override
  Future<void> openUrl(String url) async {
    try {
      await _channel.invokeMethod<Object?>('openUrl', <String, Object?>{
        'url': url,
      });
    } on MissingPluginException {
      // Non-Android platforms without the channel: nothing to open.
      throw const ExternalLinkUnavailableException();
    } on PlatformException catch (error) {
      throw ExternalLinkUnavailableException(error.message);
    }
  }
}

class ExternalLinkUnavailableException implements Exception {
  const ExternalLinkUnavailableException([this.message]);

  final String? message;

  @override
  String toString() => 'ExternalLinkUnavailableException($message)';
}
