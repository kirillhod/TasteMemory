import 'dart:convert';
import 'dart:typed_data';

import 'package:saf_stream/saf_stream.dart';
import 'package:saf_util/saf_util.dart';

/// A text file chosen by the user through the system document picker.
class PickedTextFile {
  const PickedTextFile({required this.name, required this.content});

  final String name;
  final String content;
}

/// File export/import through SAF: no storage permissions are needed, and the
/// user chooses the destination/source with the system picker (SPEC §8.4, S6.8).
abstract class FileTransfer {
  /// Saves [content] as [fileName] in a folder chosen by the user.
  /// Returns the file name, or `null` if the user cancelled.
  Future<String?> exportText({required String fileName, required String content});

  /// Lets the user pick a JSON/text file. Returns `null` if cancelled.
  Future<PickedTextFile?> pickTextFile();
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
  Future<PickedTextFile?> pickTextFile() async {
    final SafDocumentFile? file = await _util.pickFile(
      mimeTypes: const <String>['application/json', 'text/plain', 'application/octet-stream'],
    );
    if (file == null) {
      return null;
    }
    final Uint8List bytes = await _stream.readFileBytes(file.uri);
    return PickedTextFile(name: file.name, content: utf8.decode(bytes));
  }
}
