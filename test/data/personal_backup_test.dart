import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/photo_archive.dart';

import '../support/test_harness.dart';

const String _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

void main() {
  setUpTestHarness();

  test('personal backup ZIP carries personal products, verdicts and photos (ADR-046)', () async {
    final Directory dir = Directory.systemTemp.createTempSync('tm_personal_bak_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // best-effort cleanup
      }
    });
    final Uint8List photoBytes = Uint8List.fromList(base64Decode(_pngBase64));
    final File photo = File('${dir.path}/personal.png')..writeAsBytesSync(photoBytes);

    final TestHarness alice = TestHarness();
    addTearDown(alice.close);
    await alice.onboard(name: 'Алиса', withFamily: false);
    final Product product = await alice.repo.createManualProduct(
      name: 'Домашний суп',
      photoPath: photo.path,
    );
    await alice.repo.putVerdict(
      productRef: product.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      stars: 5,
      note: 'Личный секрет',
    );
    final ExportBundle bundle = await alice.repo.buildPersonalBackupBundle();
    expect(bundle.exportKind, ExportKind.personalBackup);
    expect(bundle.products.single.photoHash, photoHashHex(photoBytes));
    final Map<String, Uint8List> photos = alice.repo.collectPhotoBytes(bundle.products);
    expect(photos.keys, <String>[photoHashHex(photoBytes)]);

    final Uint8List zip = encodeExportZip(bundle, photos);
    final DecodedExportArchive decoded = decodeExportBytes(zip);
    expect(decoded.bundle.exportKind, ExportKind.personalBackup);
    expect(decoded.bundle.verdicts.single.note, 'Личный секрет');
    expect(decoded.photos[photoHashHex(photoBytes)], photoBytes);

    final TestHarness bob = TestHarness();
    addTearDown(bob.close);
    await bob.onboard(name: 'Боб', withFamily: false);
    await bob.repo.importBundle(decoded.bundle, photos: decoded.photos);
    final Product restored = (await bob.repo.productByRef(product.ref))!;
    expect(restored.name, 'Домашний суп');
    expect(restored.photoHash, photoHashHex(photoBytes));
    expect(restored.photoPath, isNotNull);
    expect(File(restored.photoPath!).readAsBytesSync(), photoBytes);
    final List<Verdict> verdicts = await bob.repo.watchVerdicts().first;
    expect(verdicts.single.note, 'Личный секрет');
    expect(verdicts.single.space, Space.personal);

    // The JSON variant stays metadata-only (photos require the ZIP).
    final String json = encodeExportBundle(bundle);
    expect(json, isNot(contains('data:image')));
  });
}
