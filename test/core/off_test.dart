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
  String get languageCode => 'en';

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

    test('reads OFF details: ingredients, allergens, quantity, categories, manufacturer, origin', () {
      final OffProduct? p = OffClient.parseResponse(<String, dynamic>{
        'status': 1,
        'product': <String, dynamic>{
          'product_name': 'Йогурт клубничный',
          'brands': 'Бренд',
          'ingredients_text_ru': ' Молоко, закваска ',
          'allergens': ' молоко ',
          'quantity': '500 г',
          'categories_ru': 'Йогурты',
          'manufacturers': 'Молочная ферма',
          'manufacturing_places': 'Россия, Москва',
        },
      });
      expect(p, isNotNull);
      expect(p!.ingredients, 'Молоко, закваска');
      expect(p.allergens, 'молоко');
      expect(p.quantity, '500 г');
      expect(p.categories, 'Йогурты');
      expect(p.manufacturer, 'Молочная ферма');
      expect(p.origin, 'Россия, Москва');
    });

    test('falls back to readable taxonomy tags and keeps details-only products', () {
      final OffProduct? p = OffClient.parseResponse(<String, dynamic>{
        'status': 1,
        'product': <String, dynamic>{
          'allergens_tags': 'en:milk, en:soya, en:milk',
          'categories_tags': 'en:dairies, en:yogurts',
          'origins_tags': 'en:russia',
          'manufacturers': 'Farm',
        },
      });
      expect(p, isNotNull);
      expect(p!.allergens, 'milk, soya');
      expect(p.categories, 'dairies, yogurts');
      expect(p.origin, 'russia');
      expect(p.manufacturer, 'Farm');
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

    test('picks OFF fields in the app language first', () {
      final Map<String, dynamic> json = <String, dynamic>{
        'status': 1,
        'product': <String, dynamic>{
          'product_name': 'Base name',
          'product_name_en': 'English name',
          'product_name_ru': 'Русское название',
          'ingredients_text': 'Base ingredients',
          'ingredients_text_en': 'Water, sugar',
          'ingredients_text_ru': 'Вода, сахар',
          'categories': 'Base category',
          'categories_en': 'Yogurts',
          'categories_ru': 'Йогурты',
        },
      };
      final OffProduct? en =
          OffClient.parseResponse(json, languageCode: 'en');
      expect(en!.name, 'English name');
      expect(en.ingredients, 'Water, sugar');
      expect(en.categories, 'Yogurts');

      final OffProduct? ru =
          OffClient.parseResponse(json, languageCode: 'ru');
      expect(ru!.name, 'Русское название');
      expect(ru.ingredients, 'Вода, сахар');
      expect(ru.categories, 'Йогурты');
    });

    test('localized OFF fields fall back to base, then the other language', () {
      final OffProduct? base = OffClient.parseResponse(<String, dynamic>{
        'status': 1,
        'product': <String, dynamic>{
          'product_name_en': 'English name',
          'product_name': 'Base name',
          'ingredients_text_ru': 'Вода, сахар',
          'categories': 'Dairies',
        },
      }, languageCode: 'en');
      expect(base!.name, 'English name');
      expect(base.ingredients, 'Вода, сахар');
      expect(base.categories, 'Dairies');

      final OffProduct? russian = OffClient.parseResponse(<String, dynamic>{
        'status': 1,
        'product': <String, dynamic>{
          'product_name_en': 'English name',
          'ingredients_text': 'Water',
        },
      }, languageCode: 'ru');
      expect(russian!.name, 'English name');
      expect(russian.ingredients, 'Water');
    });

    test('unknown or missing language code falls back to English fields', () {
      final Map<String, dynamic> json = <String, dynamic>{
        'status': 1,
        'product': <String, dynamic>{
          'product_name_en': 'English name',
          'product_name_ru': 'Русское название',
        },
      };
      expect(OffClient.parseResponse(json)!.name, 'English name');
      expect(
        OffClient.parseResponse(json, languageCode: 'de')!.name,
        'English name',
      );
    });
  });

  group('OffEnricher (async, never blocks, never breaks the card — test 20)', () {
    late AppDatabase db;
    late TasteMemoryRepository repo;

    setUp(() async {
      db = AppDatabase.memory();
      repo = TasteMemoryRepository(db, clock: () => DateTime.utc(2026, 12, 24, 12));
      await repo.completeOnboarding(name: 'Me', emoji: '🙂', withFamily: false);
    });

    tearDown(() => db.close());

    test('fallback name is replaced by the OFF name; brand, image and details are filled', () async {
      final Product p = await repo.quickAddProduct(gtin14: '04605825007430', name: 'Товар 7430');
      final _StubOff off = _StubOff(
        const OffProduct(
          name: 'Йогурт клубничный',
          brand: 'Бренд',
          imageUrl: 'https://images.off/yogurt.jpg',
          ingredients: 'Молоко, закваска',
          allergens: 'молоко',
          quantity: '500 г',
          categories: 'Йогурты',
          manufacturer: 'Молочная ферма',
          origin: 'Россия, Москва',
        ),
      );

      await OffEnricher(repo, off).enrich(p.ref);

      expect(off.calls, 1);
      final Product updated = (await repo.productByRef(p.ref))!;
      expect(updated.name, 'Йогурт клубничный');
      expect(updated.brand, 'Бренд');
      expect(updated.imageUrl, 'https://images.off/yogurt.jpg');
      expect(updated.ingredients, 'Молоко, закваска');
      expect(updated.allergens, 'молоко');
      expect(updated.quantity, '500 г');
      expect(updated.categories, 'Йогурты');
      expect(updated.manufacturer, 'Молочная ферма');
      expect(updated.origin, 'Россия, Москва');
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
      expect(OffEnricher.isFallbackName('Untitled'), isTrue);
      expect(OffEnricher.isFallbackName('Без названия'), isTrue);
      expect(OffEnricher.isFallbackName('Товар'), isTrue);
      expect(OffEnricher.isFallbackName('Товар 7430'), isTrue);
      expect(OffEnricher.isFallbackName('Product 7430'), isTrue);
      expect(OffEnricher.isFallbackName('Товарная лавка'), isFalse);
      expect(OffEnricher.isFallbackName('Product for birthday'), isFalse);
      expect(OffEnricher.isFallbackName('Йогурт'), isFalse);
    });

    test('new placeholder name is replaced by the OFF name; no match keeps it', () async {
      final Product found = await repo.quickAddProduct(gtin14: '04605825007430', name: 'Untitled');
      final _StubOff off = _StubOff(const OffProduct(name: 'Йогурт из OFF'));
      await OffEnricher(repo, off).enrich(found.ref);
      expect((await repo.productByRef(found.ref))!.name, 'Йогурт из OFF');

      final Product missing = await repo.quickAddProduct(gtin14: '04607003121549', name: 'Untitled');
      await OffEnricher(repo, _StubOff(null)).enrich(missing.ref);
      expect((await repo.productByRef(missing.ref))!.name, 'Untitled');
    });
  });
}
