import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/search/product_search.dart';
import 'package:tastememory/features/catalog/domain/catalog_view.dart';

Product _product(
  String localId,
  String name, {
  String? brand,
  String? manufacturer,
  String? gtin,
  DateTime? createdAt,
}) => Product(
  localId: localId,
  gtin: gtin,
  name: name,
  brand: brand,
  manufacturer: manufacturer,
  source: ProductSource.manual,
  createdAt: createdAt ?? DateTime.utc(2026, 1, 1),
);

bool _matches(Product product, String query) =>
    ProductSearchQuery.parse(query).scoreProduct(product) != null;

void main() {
  group('smart product search', () {
    final Product cola = _product('cola', 'Coca-Cola Zero', brand: 'Coca-Cola');
    final Product kokaKola = _product('koka', 'Кока-Кола');
    final Product kola = _product('kola', 'Кола');
    final Product chocolate = _product('chocolate', 'Шоколад молочный');
    final Product sausage = _product('sausage', 'Колбаса');
    final Product colgate = _product('colgate', 'Colgate');

    test(
      'Cyrillic and Latin spellings find each other without substring noise',
      () {
        expect(_matches(cola, 'кола'), isTrue);
        expect(_matches(kokaKola, 'кола'), isTrue);
        expect(_matches(kola, 'cola'), isTrue);
        expect(_matches(cola, 'кока-кола'), isTrue);
        expect(_matches(chocolate, 'кола'), isFalse);
        expect(_matches(sausage, 'кола'), isFalse);
        expect(_matches(colgate, 'cola'), isFalse);
      },
    );

    test(
      'phonetic spelling, stem and typo tolerance cover common variants',
      () {
        final Product snickers = _product(
          'snickers',
          'Snickers',
          brand: 'Mars',
        );
        final Product chips = _product('chips', "Пачка чипсов Lay's");
        final Product coffee = _product('coffee', 'Coffee');

        expect(_matches(snickers, 'сникерс'), isTrue);
        expect(_matches(snickers, 'снекерс'), isTrue);
        expect(_matches(chips, 'чипсы'), isTrue);
        expect(_matches(chips, 'lays'), isTrue);
        expect(_matches(coffee, 'кофе'), isTrue);
      },
    );

    test('small bilingual dictionary matches generic categories', () {
      final Product chocolate = _product('choc', 'Chocolate bar');
      final Product tea = _product('tea', 'Tea');

      expect(_matches(chocolate, 'шоколад'), isTrue);
      expect(_matches(tea, 'чай'), isTrue);
    });

    test('brand and manufacturer are separate, lower-weight fields', () {
      final Product product = _product(
        'p',
        'Напиток',
        brand: 'Coca-Cola',
        manufacturer: 'Coca-Cola HBC',
      );
      expect(_matches(product, 'кола'), isTrue);
      expect(_matches(product, 'HBC'), isTrue);
      expect(
        ProductSearchQuery.parse('кола')
            .scoreProduct(product, includeDetails: false),
        isNotNull,
      );
      expect(
        ProductSearchQuery.parse('HBC')
            .scoreProduct(product, includeDetails: false),
        isNull,
      );
    });

    test('all query words are required and can match different fields', () {
      final Product product = _product('p', 'Zero', brand: 'Coca-Cola');
      expect(_matches(product, 'кола zero'), isTrue);
      expect(_matches(product, 'кола кринж'), isFalse);
    });

    test('prefixes from three characters match the start of a word', () {
      final Product chocolate = _product('chocolate', 'Chocolate bar');
      final Product chocolateRu = _product('chocolate-ru', 'Шоколад молочный');
      final Product milk = _product('milk', 'Молоко');
      final Product exact = _product('exact', 'Choc');

      expect(_matches(chocolate, 'choc'), isTrue);
      expect(_matches(chocolateRu, 'шоко'), isTrue);
      expect(_matches(milk, 'моло'), isTrue);
      // Exact matches still outrank prefix matches.
      expect(
        ProductSearchQuery.parse('choc').scoreProduct(exact)!,
        greaterThan(ProductSearchQuery.parse('choc').scoreProduct(chocolate)!),
      );
    });

    test(
      'catalog ranks relevance above the selected sort and keeps filters',
      () {
        final DateTime day = DateTime.utc(2026, 1, 1);
        final Product a = _product('a', 'Шоколад', createdAt: day);
        final Product b = _product(
          'b',
          'Coca-Cola Zero',
          brand: 'Coca-Cola',
          createdAt: day,
        );
        final Product c = _product('c', 'Кола', createdAt: day);
        final List<Verdict> verdicts = <Verdict>[
          for (final Product p in <Product>[a, b, c])
            Verdict(
              authorId: 'me',
              productRef: p.ref,
              space: Space.personal,
              value: VerdictValue.buy,
              updatedAt: day,
              version: 1,
            ),
        ];

        final List<CatalogRow> found = buildCatalog(
          products: <Product>[a, b, c],
          verdicts: verdicts,
          myId: 'me',
          space: Space.personal,
          manifest: null,
          query: 'кола',
        );

        expect(found.map((CatalogRow row) => row.product.name), <String>[
          'Кола',
          'Coca-Cola Zero',
        ]);
        expect(found.every((CatalogRow row) => row.searchScore > 0), isTrue);
      },
    );
  });
}
