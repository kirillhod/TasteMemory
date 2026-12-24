import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/photo_archive.dart';

const String pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
final Uint8List pngBytes = base64Decode(pngBase64);

class _H {
  _H(this.docsDir) {
    db = AppDatabase.memory();
    repo = TasteMemoryRepository(
      db,
      clock: () => now,
      docsDirectory: () async => docsDir,
    );
  }

  final Directory docsDir;
  late final AppDatabase db;
  late final TasteMemoryRepository repo;
  DateTime now = DateTime.utc(2026, 12, 24, 12);

  Future<void> start({String name = 'Я', bool withFamily = false}) async {
    await repo.completeOnboarding(name: name, emoji: '🙂', withFamily: withFamily);
  }

  Future<void> close() => db.close();
}

Directory tempDocs(String prefix) {
  final Directory dir = Directory.systemTemp.createTempSync(prefix);
  addTearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on Object {
      // best-effort cleanup
    }
  });
  return dir;
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('photo hash is stored, collected and ZIP transfer stores content-addressed photo locally', () async {
    final Directory aliceDocs = tempDocs('tm_alice_');
    final Directory bobDocs = tempDocs('tm_bob_');
    final _H alice = _H(aliceDocs);
    addTearDown(alice.close);
    await alice.start(withFamily: true);
    await alice.repo.createGroup(name: 'Группа');

    final File source = File('${aliceDocs.path}/source.png')..writeAsBytesSync(pngBytes);
    final Product product = await alice.repo.createManualProduct(
      name: 'Йогурт',
      photoPath: source.path,
    );
    final String hash = photoHashHex(pngBytes);
    expect(product.photoHash, hash);
    await alice.repo.putVerdict(
      productRef: product.ref,
      space: Space.group,
      value: VerdictValue.buy,
    );

    final ExportBundle bundle = await alice.repo.buildGroupExportBundle();
    expect(bundle.products.single.photoHash, hash);
    final Map<String, Uint8List> photos = alice.repo.collectPhotoBytes(bundle.products);
    expect(photos[hash], pngBytes);

    final Uint8List zip = encodeExportZip(bundle, photos);
    final DecodedExportArchive decoded = decodeExportBytes(zip);

    final _H bob = _H(bobDocs);
    addTearDown(bob.close);
    await bob.start();
    await bob.repo.importBundle(decoded.bundle, photos: decoded.photos);

    final Product imported = (await bob.repo.productByRef(product.ref))!;
    expect(imported.photoHash, hash);
    expect(imported.photoPath, isNotNull);
    expect(imported.photoPath, startsWith(bobDocs.path));
    expect(imported.photoPath, contains(hash));
    expect(File(imported.photoPath!).readAsBytesSync(), pngBytes);
  });

  test('updateProduct recomputes photoHash when the photo changes or is removed', () async {
    final Directory docs = tempDocs('tm_edit_');
    final _H h = _H(docs);
    addTearDown(h.close);
    await h.start();
    final File p1 = File('${docs.path}/p1.png')..writeAsBytesSync(pngBytes);
    final Product created = await h.repo.createManualProduct(name: 'Сыр', photoPath: p1.path);
    expect(created.photoHash, photoHashHex(pngBytes));

    // Different bytes -> different hash.
    final List<int> otherBytes = <int>[...pngBytes, 42];
    final File p2 = File('${docs.path}/p2.png')..writeAsBytesSync(otherBytes);
    final Product changed = await h.repo.updateProduct(
      ref: created.ref,
      name: 'Сыр',
      photoPath: p2.path,
    );
    expect(changed.photoHash, photoHashHex(otherBytes));
    expect(changed.photoHash, isNot(created.photoHash));

    // Unchanged photo parameter keeps the hash; removed photo clears it.
    final Product kept = await h.repo.updateProduct(ref: created.ref, name: 'Сыр 2', brand: 'Бренд');
    expect(kept.photoHash, changed.photoHash);
    final Product removed = await h.repo.updateProduct(ref: created.ref, name: 'Сыр 2', photoPath: null);
    expect(removed.photoPath, isNull);
    expect(removed.photoHash, isNull);
  });

  test('an older imported photo never overwrites a newer local photo', () async {
    final Directory aliceDocs = tempDocs('tm_a2_');
    final Directory bobDocs = tempDocs('tm_b2_');
    final _H alice = _H(aliceDocs);
    addTearDown(alice.close);
    await alice.start(withFamily: true);
    await alice.repo.createGroup(name: 'Группа');

    final List<int> oldBytes = <int>[...pngBytes, 1];
    final List<int> newBytes = <int>[...pngBytes, 2];
    final File oldFile = File('${aliceDocs.path}/old.png')..writeAsBytesSync(oldBytes);
    final Product created = await alice.repo.createManualProduct(
      name: 'Творог',
      photoPath: oldFile.path,
    );
    await alice.repo.putVerdict(
      productRef: created.ref,
      space: Space.group,
      value: VerdictValue.buy,
    );
    final ExportBundle oldBundle = await alice.repo.buildGroupExportBundle();
    final Uint8List oldZip = encodeExportZip(
      oldBundle,
      alice.repo.collectPhotoBytes(oldBundle.products),
    );

    // Alice updates the photo later.
    alice.now = alice.now.add(const Duration(minutes: 10));
    final File newFile = File('${aliceDocs.path}/new.png')..writeAsBytesSync(newBytes);
    await alice.repo.updateProduct(ref: created.ref, name: 'Творог', photoPath: newFile.path);
    final ExportBundle newBundle = await alice.repo.buildGroupExportBundle();
    final Uint8List newZip = encodeExportZip(
      newBundle,
      alice.repo.collectPhotoBytes(newBundle.products),
    );

    final _H bob = _H(bobDocs);
    addTearDown(bob.close);
    await bob.start();
    await bob.repo.importBundle(decodeExportBytes(oldZip).bundle, photos: decodeExportBytes(oldZip).photos);
    await bob.repo.importBundle(decodeExportBytes(newZip).bundle, photos: decodeExportBytes(newZip).photos);
    Product synced = (await bob.repo.productByRef(created.ref))!;
    expect(synced.photoHash, photoHashHex(newBytes));
    expect(File(synced.photoPath!).readAsBytesSync(), newBytes);

    // Re-importing the older archive must not roll the photo back.
    await bob.repo.importBundle(decodeExportBytes(oldZip).bundle, photos: decodeExportBytes(oldZip).photos);
    synced = (await bob.repo.productByRef(created.ref))!;
    expect(synced.photoHash, photoHashHex(newBytes));
    expect(File(synced.photoPath!).readAsBytesSync(), newBytes);
  });
}
