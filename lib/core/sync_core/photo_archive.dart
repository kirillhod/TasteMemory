import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../models/models.dart';
import 'export_format.dart';
import 'photo_hash.dart';

export 'photo_hash.dart';

/// Name of the JSON bundle entry inside a "with photos" ZIP archive.
const String kArchiveJsonName = 'tastememory-export.json';

/// Folder prefix of content-addressed product photos inside the archive.
const String kArchivePhotosDir = 'photos/';

/// A decoded export: the validated JSON bundle plus any photo bytes found in a
/// ZIP archive (keyed by SHA-256 hex). Plain JSON imports have no photos.
class DecodedExportArchive {
  const DecodedExportArchive({required this.bundle, this.photos = const <String, Uint8List>{}});

  final ExportBundle bundle;
  final Map<String, Uint8List> photos;
}

bool looksLikeZip(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
    return false;
  }
  return (bytes[2] == 0x03 && bytes[3] == 0x04) || (bytes[2] == 0x05 && bytes[3] == 0x06);
}

/// Encodes [bundle] and its product photos into one ZIP archive:
/// `tastememory-export.json` + `photos/<sha256>.webp`.
Uint8List encodeExportZip(ExportBundle bundle, Map<String, Uint8List> photosByHash) {
  final Archive archive = Archive();
  final List<int> jsonBytes = utf8.encode(encodeExportBundle(bundle));
  archive.addFile(ArchiveFile(kArchiveJsonName, jsonBytes.length, jsonBytes));
  final List<String> hashes = photosByHash.keys.toList()..sort();
  for (final String hash in hashes) {
    final Uint8List bytes = photosByHash[hash]!;
    // Never pack bytes under a hash they do not match (stale local row): the
    // receiver would reject the whole archive. Skip the orphan photo instead.
    if (!isPhotoHashHex(hash) || photoHashHex(bytes) != hash) {
      continue;
    }
    archive.addFile(ArchiveFile('$kArchivePhotosDir$hash.webp', bytes.length, bytes));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

/// Decodes and fully validates a ZIP export. Any damage or hash mismatch
/// refuses the WHOLE archive before anything is written (invariant 5).
DecodedExportArchive decodeExportZip(Uint8List bytes) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes, verify: true);
  } on Object {
    throw const ImportFormatException(ImportProblem.brokenJson, detail: 'damaged zip');
  }
  String? jsonText;
  final Map<String, Uint8List> photos = <String, Uint8List>{};
  for (final ArchiveFile file in archive.files) {
    if (!file.isFile) {
      continue;
    }
    final String name = file.name.replaceAll('\\', '/');
    if (name == kArchiveJsonName ||
        (!name.startsWith(kArchivePhotosDir) && name.endsWith('.json') && jsonText == null)) {
      if (name == kArchiveJsonName || jsonText == null) {
        try {
          jsonText = utf8.decode(file.content);
        } on FormatException {
          throw const ImportFormatException(ImportProblem.brokenJson, detail: 'non-UTF8 JSON in archive');
        }
      }
    } else if (name.startsWith(kArchivePhotosDir)) {
      final String base = name.substring(kArchivePhotosDir.length);
      final int dot = base.lastIndexOf('.');
      final String hash = dot > 0 ? base.substring(0, dot) : base;
      final Uint8List data = Uint8List.fromList(file.content);
      if (!isPhotoHashHex(hash) || photoHashHex(data) != hash) {
        throw const ImportFormatException(
          ImportProblem.invalidData,
          issue: ImportIssue.archivePhotoHashMismatch,
          detail: 'photo hash mismatch',
        );
      }
      photos[hash] = data;
    }
  }
  if (jsonText == null) {
    throw const ImportFormatException(ImportProblem.unsupportedFormat, detail: 'no JSON in archive');
  }
  final ExportBundle bundle = decodeExportBundle(jsonText);
  return DecodedExportArchive(bundle: bundle, photos: photos);
}

/// Auto-detects plain JSON vs ZIP export bytes.
DecodedExportArchive decodeExportBytes(Uint8List bytes) {
  if (looksLikeZip(bytes)) {
    return decodeExportZip(bytes);
  }
  final String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    throw const ImportFormatException(ImportProblem.brokenJson, detail: 'file is not UTF-8');
  }
  return DecodedExportArchive(bundle: decodeExportBundle(text));
}
