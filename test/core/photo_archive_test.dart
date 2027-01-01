import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/photo_archive.dart';

import '../support/fixtures.dart';

const String gtinA = '04605825007430';

void main() {
  final Uint8List photoBytes = Uint8List.fromList(
    <int>[...'RIFF'.codeUnits, 0, 0, 0, 0, ...'WEBP'.codeUnits, ...'fake-photo-bytes'.codeUnits],
  );
  final String hash = photoHashHex(photoBytes);

  ExportBundle groupBundle({String? photoHash}) => ExportBundle(
    exportedAt: t0,
    exportKind: ExportKind.group,
    manifest: manifest(members: <GroupMember>[member('me', name: 'Me', role: MemberRole.owner)]),
    authors: <AuthorProfile>[author('me', name: 'Me')],
    products: <Product>[
      gtinProduct(gtinA, name: 'Йогурт').copyWith(
        photoPath: '/old-device/photos/photo.webp',
        photoHash: photoHash,
      ),
    ],
    verdicts: <Verdict>[
      verdict(author: 'me', productRef: gtinA, space: Space.group),
    ],
  );

  test('photo hash is lowercase SHA-256 hex', () {
    expect(hash, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(photoHashHex(photoBytes), hash);
  });

  test('ZIP archive round-trips bundle + photos and auto-detects ZIP vs JSON', () {
    final ExportBundle bundle = groupBundle(photoHash: hash);
    // photo_path is device-local and stripped from every encoded bundle
    // (ADR-052); only photo_hash travels.
    final ExportBundle portable = bundle.copyWith(
      products: <Product>[
        for (final Product p in bundle.products) p.copyWith(photoPath: null),
      ],
    );
    final Uint8List zip = encodeExportZip(bundle, <String, Uint8List>{hash: photoBytes});
    expect(looksLikeZip(zip), isTrue);
    expect(zip.sublist(0, 2), <int>[0x50, 0x4B]);

    final DecodedExportArchive decoded = decodeExportBytes(zip);
    expect(decoded.bundle, portable);
    expect(decoded.bundle.products.single.photoPath, isNull);
    expect(decoded.bundle.products.single.photoHash, hash);
    expect(decoded.photos.keys, <String>[hash]);
    expect(decoded.photos[hash], photoBytes);

    final DecodedExportArchive plain = decodeExportBytes(
      Uint8List.fromList(utf8.encode(encodeExportBundle(bundle))),
    );
    expect(plain.bundle, portable);
    expect(plain.photos, isEmpty);
  });

  test('encodeExportZip skips photos whose bytes do not match the hash', () {
    final Uint8List zip = encodeExportZip(
      groupBundle(photoHash: hash),
      <String, Uint8List>{hash: Uint8List.fromList(<int>[1, 2, 3])},
    );
    final DecodedExportArchive decoded = decodeExportBytes(zip);
    expect(decoded.photos, isEmpty);
    expect(decoded.bundle.products.single.photoHash, hash);
  });

  test('photo bytes that do not match their hash refuse the whole archive', () {
    final Archive archive = Archive();
    final List<int> jsonBytes = utf8.encode(encodeExportBundle(groupBundle(photoHash: hash)));
    archive.addFile(ArchiveFile(kArchiveJsonName, jsonBytes.length, jsonBytes));
    final Uint8List wrong = Uint8List.fromList(<int>[1, 2, 3]);
    archive.addFile(ArchiveFile('$kArchivePhotosDir$hash.webp', wrong.length, wrong));
    final Uint8List zip = Uint8List.fromList(ZipEncoder().encode(archive));
    expect(
      () => decodeExportBytes(zip),
      throwsA(
        isA<ImportFormatException>().having(
          (ImportFormatException e) => e.problem,
          'problem',
          ImportProblem.invalidData,
        ),
      ),
    );
  });

  test('ZIP without a JSON bundle is refused as unsupported', () {
    final Archive archive = Archive();
    archive.addFile(ArchiveFile('photos/$hash.webp', photoBytes.length, photoBytes));
    final Uint8List zip = Uint8List.fromList(ZipEncoder().encode(archive));
    expect(
      () => decodeExportBytes(zip),
      throwsA(
        isA<ImportFormatException>().having(
          (ImportFormatException e) => e.problem,
          'problem',
          ImportProblem.unsupportedFormat,
        ),
      ),
    );
  });

  test('corrupted ZIP / non-UTF8 / non-JSON bytes are refused as broken', () {
    expect(
      () => decodeExportBytes(Uint8List.fromList(<int>[0x50, 0x4B, 0x03, 0x04, 1, 2, 3])),
      throwsA(isA<ImportFormatException>()),
    );
    expect(
      () => decodeExportBytes(Uint8List.fromList(<int>[0xFF, 0xFE, 0xFD])),
      throwsA(
        isA<ImportFormatException>().having(
          (ImportFormatException e) => e.problem,
          'problem',
          ImportProblem.brokenJson,
        ),
      ),
    );
  });
}
