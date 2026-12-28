import 'package:flutter/services.dart';

/// Deep link receiver for `https://kirillhod.github.io/TasteMemory/#...`
/// (Android App Links) and legacy `tastememory://invite?...` links opened from
/// the system share sheet or a browser.
abstract class InviteLinkGateway {
  Future<String?> takeInviteLink();

  /// Called when a new VIEW intent with an invite link arrives while running.
  void setAvailableHandler(void Function()? handler);
}

class MethodChannelInviteLinkGateway implements InviteLinkGateway {
  const MethodChannelInviteLinkGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.kirillhod.tastememory/invite',
  );

  @override
  Future<String?> takeInviteLink() async {
    try {
      return await _channel.invokeMethod<String>('takeInviteLink');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  void setAvailableHandler(void Function()? handler) {
    _channel.setMethodCallHandler(
      handler == null
          ? null
          : (MethodCall call) async {
              if (call.method == 'inviteLinkAvailable') {
                handler();
              }
              return null;
            },
    );
  }
}
