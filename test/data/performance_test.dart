import 'dart:io' show Platform;

import 'package:drift/drift.dart' show Batch, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/features/catalog/domain/catalog_view.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  test('catalog search over 5000 products stays within budget (S1: 200 ms dev, 1 s CI)', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    final String me = (await h.repo.myProfile())!.id;
    final DateTime created = h.clock();

    final List<ProductsCompanion> productRows = <ProductsCompanion>[];
    final List<VerdictsCompanion> verdictRows = <VerdictsCompanion>[];
    for (var i = 0; i < 5000; i++) {
      final String gtin = (4600000000000 + i).toString().padLeft(13, '0');
      final String name = i == 4777
          ? 'Йогурт клубничный 4777'
          : 'Товар номер $i ${i.isEven ? 'кефир' : 'сыр'}';
      productRows.add(
        ProductsCompanion.insert(
          ref: gtin,
          localId: 'local-$i',
          gtin: Value<String?>(gtin),
          name: name,
          source: ProductSource.off,
          createdAt: created,
        ),
      );
      verdictRows.add(
        VerdictsCompanion.insert(
          authorId: me,
          productRef: gtin,
          space: Space.personal,
          value: i.isEven ? VerdictValue.buy : VerdictValue.never,
          updatedAt: created,
          version: 1,
        ),
      );
    }
    await h.db.batch((Batch batch) {
      batch.insertAll(h.db.products, productRows);
      batch.insertAll(h.db.verdicts, verdictRows);
    });

    final Stopwatch sw = Stopwatch()..start();
    final List<Product> products = await h.repo.watchProducts().first;
    final List<Verdict> verdicts = await h.repo.watchVerdicts().first;
    final List<CatalogRow> found = buildCatalog(
      products: products,
      verdicts: verdicts,
      myId: me,
      space: Space.personal,
      manifest: null,
      query: 'клубничный 4777',
    );
    sw.stop();
    // ignore: avoid_print
    print('5000 search: ${sw.elapsedMilliseconds} ms');

    expect(found, hasLength(1));
    expect(found.single.product.name, contains('4777'));
    // GitHub-hosted runners are noisy and slower than the dev host; the strict
    // 200 ms target stays asserted on the local machine.
    final int budgetMs =
        Platform.environment['GITHUB_ACTIONS'] == 'true' ? 1000 : 200;
    expect(sw.elapsedMilliseconds, lessThan(budgetMs));

    final List<CatalogRow> red = buildCatalog(
      products: products,
      verdicts: verdicts,
      myId: me,
      space: Space.personal,
      manifest: null,
      filter: CatalogFilter.never,
    );
    expect(red, hasLength(2500));
    expect(red.every((CatalogRow r) => r.myValue == VerdictValue.never), isTrue);
  });

  test('preview of a 5000-product personal backup stays under 2 s', () async {
    // Whole-second clock matches what SQLite stores (no phantom millisecond
    // difference when the same bundle is previewed again).
    final TestHarness h = TestHarness(clock: () => DateTime.utc(2026, 12, 24, 12));
    addTearDown(h.close);
    await h.onboard();
    final AuthorProfile me = (await h.repo.myProfile())!;
    final DateTime now = h.clock();
    const int count = 5000;
    final ExportBundle bundle = ExportBundle(
      exportedAt: now,
      exportKind: ExportKind.personalBackup,
      profile: me,
      authors: <AuthorProfile>[me],
      products: <Product>[
        for (var i = 0; i < count; i++)
          Product(
            localId: 'local-$i',
            name: 'Товар номер $i ${i.isEven ? 'кефир' : 'сыр'}',
            source: ProductSource.manual,
            createdAt: now,
          ),
      ],
      verdicts: <Verdict>[
        for (var i = 0; i < count; i++)
          Verdict(
            authorId: me.id,
            productRef: 'local-$i',
            space: Space.personal,
            value: i.isEven ? VerdictValue.buy : VerdictValue.never,
            updatedAt: now,
            version: 1,
          ),
      ],
    );

    final Stopwatch encode = Stopwatch()..start();
    final String json = encodeExportBundle(bundle);
    encode.stop();
    // ignore: avoid_print
    print('5000 encode: ${encode.elapsedMilliseconds} ms, ${json.length} chars');

    final Stopwatch decode = Stopwatch()..start();
    final ExportBundle decoded = decodeExportBundle(json);
    decode.stop();
    // ignore: avoid_print
    print('5000 decode+validate: ${decode.elapsedMilliseconds} ms');
    expect(decoded.products, hasLength(count));

    final Stopwatch preview = Stopwatch()..start();
    final ImportPreview result = await h.repo.previewImportSource(json);
    preview.stop();
    // ignore: avoid_print
    print('5000 preview from source: ${preview.elapsedMilliseconds} ms');
    expect(result.newProducts, count);
    expect(result.newVerdicts, count);
    expect(preview.elapsedMilliseconds, lessThan(2000));

    final Stopwatch previewBundle = Stopwatch()..start();
    final ImportPreview fromBundle = await h.repo.previewImportBundle(decoded);
    previewBundle.stop();
    // ignore: avoid_print
    print('5000 preview bundle: ${previewBundle.elapsedMilliseconds} ms');
    expect(fromBundle.newProducts, count);

    final Stopwatch import = Stopwatch()..start();
    final ImportResult imported = await h.repo.importBundle(decoded);
    import.stop();
    // ignore: avoid_print
    print('5000 import: ${import.elapsedMilliseconds} ms');
    expect(imported.productsAdded, count);
    expect(imported.verdictsAdded, count);
    // A full 5000-product import runs in one transaction and must stay well
    // below the Android ANR threshold on the host debug VM as a guard.
    expect(import.elapsedMilliseconds, lessThan(5000));

    final Stopwatch export = Stopwatch()..start();
    final ExportBundle backup = await h.repo.buildPersonalBackupBundle();
    final String out = encodeExportBundle(backup);
    export.stop();
    // ignore: avoid_print
    print('5000 export+encode: ${export.elapsedMilliseconds} ms, ${out.length} chars');
    expect(backup.products, hasLength(count));

    // Re-importing the same bundle is a no-op in preview.
    final Stopwatch again = Stopwatch()..start();
    final ImportPreview repeat = await h.repo.previewImportBundle(decoded);
    again.stop();
    // ignore: avoid_print
    print('5000 repeat preview: ${again.elapsedMilliseconds} ms new=${repeat.newVerdicts} upd=${repeat.updatedVerdicts} unch=${repeat.unchangedVerdicts}');
    expect(repeat.newProducts, 0);
    expect(repeat.updatedProducts, 0);
    expect(repeat.unchangedVerdicts, count);
  });
}
