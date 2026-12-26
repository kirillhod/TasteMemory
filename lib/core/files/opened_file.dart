import 'package:flutter/services.dart';

import 'export_file_name.dart';

/// Result of polling the launch/onNewIntent "Open with" file from Android.
enum OpenedFileStatus { none, ok, unsupportedName, error }

class OpenedFilePayload {
  const OpenedFilePayload({
    required this.status,
    this.name = '',
    this.bytes,
    this.error,
  });

  final OpenedFileStatus status;
  final String name;
  final Uint8List? bytes;
  final String? error;
}

/// Native bridge implemented in `MainActivity.kt` (`open_file` channel).
abstract class OpenedFileGateway {
  Future<OpenedFilePayload> takeOpenedFile();

  /// Called when a new VIEW intent arrives while the app is already running.
  void setAvailableHandler(void Function()? handler);
}

class MethodChannelOpenedFileGateway implements OpenedFileGateway {
  const MethodChannelOpenedFileGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.kirillhod.tastememory/open_file',
  );

  @override
  Future<OpenedFilePayload> takeOpenedFile() async {
    try {
      final Map<Object?, Object?>? map =
          await _channel.invokeMapMethod<Object?, Object?>('takeOpenedFile');
      if (map == null) {
        return const OpenedFilePayload(status: OpenedFileStatus.none);
      }
      final String status = (map['status'] as String?) ?? '';
      final String name = (map['name'] as String?) ?? '';
      final Object? rawBytes = map['bytes'];
      if (status == 'unsupportedName') {
        return OpenedFilePayload(
          status: OpenedFileStatus.unsupportedName,
          name: name,
        );
      }
      if (status == 'ok' &&
          rawBytes is Uint8List &&
          (isTasteMemoryExportFileName(name) || isTasteMemoryInviteFileName(name))) {
        return OpenedFilePayload(
          status: OpenedFileStatus.ok,
          name: name,
          bytes: rawBytes,
        );
      }
      if (status == 'ok') {
        // Defensive second check if the native guard and Dart disagree.
        return OpenedFilePayload(
          status: OpenedFileStatus.unsupportedName,
          name: name,
        );
      }
      return OpenedFilePayload(
        status: OpenedFileStatus.error,
        name: name,
        error: 'unexpected response',
      );
    } on MissingPluginException {
      return const OpenedFilePayload(status: OpenedFileStatus.none);
    } on PlatformException catch (error) {
      return OpenedFilePayload(
        status: OpenedFileStatus.error,
        error: error.message ?? error.code,
      );
    }
  }

  @override
  void setAvailableHandler(void Function()? handler) {
    _channel.setMethodCallHandler(
      handler == null
          ? null
          : (MethodCall call) async {
              if (call.method == 'openedFileAvailable') {
                handler();
              }
              return null;
            },
    );
  }
}
