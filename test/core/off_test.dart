import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/off/off_client.dart';
import 'package:tastememory/core/off/off_enricher.dart';

class _StubOff implements OffClient {
  _StubOff(this.result, {this.error = false});

  final OffProduct? result;
  final bool error;
  int calls = 0;

  @override
  Future<OffProduct?> fetchByGtin(String gtin14) async {
    calls++;
    if (error) {
      throw StateError('OFF is down');
    }
    return result;
  }
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('OffClient.parseResponse', () {
    test('reads name, brand and image from a found product', () {
      final OffProduct? p = OffClient.parseResponse(<String, dynamic>{
        'status': 1,
        'product': <String, dynamic>{
          'product_name': ' Йогурт клубничный ',
          'brands': 'Бренд',
          'image_front_small_url': 'https://images.off/small.jpg',
          'image_front_url': 'https://images.off/full.jpg',
        },
      });
      expect(p, isNotNull);
      expect(p!.name, 'Йогурт клубничный');
      expect(p.brand, 'Бренд');
      expect(p.imageUrl, 'https://images.off/small.jpg');
    });

    test('accepts string status "1" and falls back to the full image', () {
      final OffProduct? p = OffClient.parseResponse(<String, dynamic>{
        'status': '1',
        'product': <String, dynamic>{
          'product_name': 'Кефир',
          'image_front_small_url': '',
          'image_front_url': 'https://images.off/full.jpg',
        },
      });
      expect(p!.name, 'Кефир');
      expect(p.brand, isNull);
      expect(p.imageUrl, 'https://images.off/full.jpg');
    });

    test('returns null for "not found", malformed or empty products', () {
      expect(OffClient.parseResponse(<String, dynamic>{'status': 0}), isNull);
      expect(OffClient.parseResponse(<String, dynamic>{'status': 1}), isNull);
      expect(OffClient.parseResponse(<String, dynamic>{'status': 1, 'product': 'x'}), isNull);
      expect(
        OffClient.parseResponse(<String, dynamic>{
          'status': 1,
          'product': <String, dynamic>{'product_name': '  ', 'brands': null},
        }),
        isNull,
      );
    });

    test('strips leading zeros when building the OFF code', () {
      expect(OffClient.toOffCode('04605825007430'), '4605825007430');
      expect(OffClient.toOffCode('00000096385074'), '96385074');
      expect(OffClient.toOffCode('00036000291452'), '36000291452');
    });
  });

  group('OffEnricher (async, never blocks, never breaks the card — test 20)', () {
    late AppDatabase db;
    late TasteMemoryRepository repo;

    setUp(() async {
      db = AppDatabase.memory();
      repo = TasteMemoryRepository(db, clock: () => DateTime.utc(2026, 12, 24, 12));
      await repo.completeOnboarding(name: 'Я', emoji: '🙂', withFamily: false);
    });

    tearDown(() => db.close());

    test('fallback name is replaced by the OFF name; brand and image are filled', () async {
      final Product p = await repo.quickAddProduct(gtin14: '04605825007430', name: 'Товар 7430');
      final _StubOff off = _StubOff(
        const OffProduct(
          name: 'Йогурт клубничный',
          brand: 'Бренд',
          imageUrl: 'https://images.off/yogurt.jpg',
        ),
      );

      await OffEnricher(repo, off).enrich(p.ref);

      expect(off.calls, 1);
      final Product updated = (await repo.productByRef(p.ref))!;
      expect(updated.name, 'Йогурт клубничный');
      expect(updated.brand, 'Бренд');
      expect(updated.imageUrl, 'https://images.off/yogurt.jpg');
    });

    test('a name typed by the owner is never overwritten', () async {
      final Product p = await repo.quickAddProduct(gtin14: '04605825007430', name: 'Мой любимый йогурт');
      final _StubOff off = _StubOff(const OffProduct(name: 'Йогурт из OFF', brand: 'Бренд'));

      await OffEnricher(repo, off).enrich(p.ref);

      final Product updated = (await repo.productByRef(p.ref))!;
      expect(updated.name, 'Мой любимый йогурт');
      expect(updated.brand, 'Бренд');
    });

    test('OFF down / garbage response: enrichment is swallowed, the product stays usable', () async {
      final Product p = await repo.quickAddProduct(gtin14: '04605825007430', name: 'Товар 7430');
      await OffEnricher(repo, _StubOff(null, error: true)).enrich(p.ref);
      await OffEnricher(repo, _StubOff(null)).enrich(p.ref);

      final Product unchanged = (await repo.productByRef(p.ref))!;
      expect(unchanged.name, 'Товар 7430');
      expect(unchanged.brand, isNull);
    });

    test('manual products without GTIN never trigger an OFF request', () async {
      final Product p = await repo.createManualProduct(name: 'Бабушкин суп');
      final _StubOff off = _StubOff(const OffProduct(name: 'Не должно примениться'));

      await OffEnricher(repo, off).enrich(p.ref);

      expect(off.calls, 0);
      expect((await repo.productByRef(p.ref))!.name, 'Бабушкин суп');
    });

    test('isFallbackName recognises generated placeholder names only', () {
      expect(OffEnricher.isFallbackName('Товар'), isTrue);
      expect(OffEnricher.isFallbackName('Товар 7430'), isTrue);
      expect(OffEnricher.isFallbackName('Product 7430'), isTrue);
      expect(OffEnricher.isFallbackName('Товарная лавка'), isFalse);
      expect(OffEnricher.isFallbackName('Йогурт'), isFalse);
    });
  });
}
