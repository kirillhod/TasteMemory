import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Native system share sheet (`Intent.ACTION_SEND`): text or a local file.
abstract class ShareGateway {
  Future<void> shareText({required String text, String? subject});

  /// Shares a local file through the system chooser. The file is written to
  /// the app cache and exposed with a temporary `content://` URI, so no storage
  /// permission is needed and the receiving app gets read access only.
  Future<void> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? subject,
  });
}

class MethodChannelShareGateway implements ShareGateway {
  const MethodChannelShareGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.kirillhod.tastememory/share',
  );

  /// Subfolder of the app cache served by AndroidX `FileProvider`.
  static const String sharedExportsDir = 'shared_exports';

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

  @override
  Future<void> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? subject,
  }) async {
    final Directory cache = await getTemporaryDirectory();
    final Directory root = Directory(p.join(cache.path, sharedExportsDir));
    await root.create(recursive: true);
    await _removeOldShares(root);

    // A unique subfolder keeps the visible file name unchanged while avoiding
    // overwriting a previous share that a messenger may still be uploading.
    final Directory dir = Directory(
      p.join(root.path, DateTime.now().microsecondsSinceEpoch.toString()),
    );
    await dir.create(recursive: true);
    final File file = File(p.join(dir.path, p.basename(fileName)));
    await file.writeAsBytes(bytes, flush: true);

    try {
      await _channel.invokeMethod<Object?>('shareFile', <String, Object?>{
        'path': file.path,
        'mimeType': mimeType,
        'subject': subject,
      });
    } on MissingPluginException {
      throw const ShareUnavailableException();
    } on PlatformException catch (error) {
      throw ShareUnavailableException(error.message);
    }
  }

  /// Best-effort cleanup: a receiver may still be reading a recent file, so
  /// keep shares for a day and let the OS clear the cache sooner if needed.
  Future<void> _removeOldShares(Directory root) async {
    final DateTime cutoff = DateTime.now().subtract(const Duration(days: 1));
    try {
      await for (final FileSystemEntity entity in root.list(followLinks: false)) {
        final FileStat stat = await entity.stat();
        if (stat.modified.isBefore(cutoff)) {
          await entity.delete(recursive: true);
        }
      }
    } on Object {
      // Cache cleanup must never block sharing.
    }
  }
}

class ShareUnavailableException implements Exception {
  const ShareUnavailableException([this.message]);

  final String? message;

  @override
  String toString() => 'ShareUnavailableException($message)';
}
