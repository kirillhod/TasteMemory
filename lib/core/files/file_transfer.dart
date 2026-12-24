import 'dart:convert';
import 'dart:typed_data';

import 'package:saf_stream/saf_stream.dart';
import 'package:saf_util/saf_util.dart';

/// A file chosen by the user through the system document picker.
class PickedFile {
  const PickedFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// File export/import through SAF: no storage permissions are needed, and the
/// user chooses the destination/source with the system picker (SPEC §8.4, S6.8).
abstract class FileTransfer {
  /// Saves UTF-8 [content] as [fileName] in a folder chosen by the user.
  /// Returns the file name, or `null` if the user cancelled.
  Future<String?> exportText({required String fileName, required String content});

  /// Saves binary [bytes] (e.g. a "with photos" ZIP) as [fileName] in a folder
  /// chosen by the user. Returns the file name, or `null` if cancelled.
  Future<String?> exportBytes({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  });

  /// Lets the user pick an export file (JSON or a "with photos" ZIP).
  /// Returns `null` if cancelled.
  Future<PickedFile?> pickExportFile();
}

class SafFileTransfer implements FileTransfer {
  final SafUtil _util = SafUtil();
  final SafStream _stream = SafStream();

  @override
  Future<String?> exportText({required String fileName, required String content}) async {
    final SafDocumentFile? dir = await _util.pickDirectory(
      writePermission: true,
      persistablePermission: true,
    );
    if (dir == null) {
      return null;
    }
    await _stream.writeFileBytes(
      dir.uri,
      fileName,
      'application/json',
      Uint8List.fromList(utf8.encode(content)),
      overwrite: true,
    );
    return fileName;
  }

  @override
  Future<String?> exportBytes({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final SafDocumentFile? dir = await _util.pickDirectory(
      writePermission: true,
      persistablePermission: true,
    );
    if (dir == null) {
      return null;
    }
    await _stream.writeFileBytes(dir.uri, fileName, mimeType, bytes, overwrite: true);
    return fileName;
  }

  @override
  Future<PickedFile?> pickExportFile() async {
    final SafDocumentFile? file = await _util.pickFile(
      mimeTypes: const <String>[
        'application/json',
        'text/plain',
        'application/zip',
        'application/x-zip-compressed',
        'application/octet-stream',
      ],
    );
    if (file == null) {
      return null;
    }
    final Uint8List bytes = await _stream.readFileBytes(file.uri);
    return PickedFile(name: file.name, bytes: bytes);
  }
}
