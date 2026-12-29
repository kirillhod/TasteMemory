import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/catalog/domain/catalog_view.dart';

Product _product(String localId, String name, DateTime createdAt) => Product(
  localId: localId,
  name: name,
  source: ProductSource.manual,
  createdAt: createdAt,
);

Verdict _verdict(
  String productRef, {
  required VerdictValue value,
  int? stars,
  String? note,
  required DateTime updatedAt,
  bool deleted = false,
}) => Verdict(
  authorId: 'me',
  productRef: productRef,
  space: Space.personal,
  value: value,
  stars: stars,
  note: note,
  updatedAt: updatedAt,
  version: 1,
  deleted: deleted,
);

void main() {
  final DateTime day1 = DateTime.utc(2026, 1, 1);
  final DateTime day2 = DateTime.utc(2026, 1, 2);
  final DateTime day3 = DateTime.utc(2026, 1, 3);
  final DateTime day5 = DateTime.utc(2026, 1, 5);

  final List<Product> products = <Product>[
    _product('alpha', 'Alpha', day1),
    _product('beta', 'Beta', day3),
    _product('gamma', 'Gamma', day2),
  ];
  final List<Verdict> verdicts = <Verdict>[
    _verdict('alpha', value: VerdictValue.buy, stars: 3, updatedAt: day5),
    _verdict('beta', value: VerdictValue.neutral, stars: 5, updatedAt: day1),
  ];

  List<String> names(CatalogSort sort) => buildCatalog(
    products: products,
    verdicts: verdicts,
    myId: 'me',
    space: Space.personal,
    manifest: null,
    sort: sort,
  ).map((CatalogRow row) => row.product.name).toList();

  test('sorts by name, recently added, recently rated and my stars', () {
    expect(names(CatalogSort.nameAsc), <String>['Alpha', 'Beta', 'Gamma']);
    expect(names(CatalogSort.recentlyAdded), <String>['Beta', 'Gamma', 'Alpha']);
    expect(names(CatalogSort.recentlyRated), <String>['Alpha', 'Beta', 'Gamma']);
    expect(names(CatalogSort.myStars), <String>['Beta', 'Alpha', 'Gamma']);
  });

  test('unrated filter includes products without a verdict and tombstone-only rows', () {
    final List<Product> allProducts = <Product>[
      ...products,
      _product('delta', 'Delta', day1),
    ];
    final List<Verdict> allVerdicts = <Verdict>[
      ...verdicts,
      _verdict('delta', value: VerdictValue.never, updatedAt: day1, deleted: true),
    ];

    final List<CatalogRow> all = buildCatalog(
      products: allProducts,
      verdicts: allVerdicts,
      myId: 'me',
      space: Space.personal,
      manifest: null,
    );
    expect(countCatalogFilters(all), <CatalogFilter, int>{
      CatalogFilter.all: 4,
      CatalogFilter.buy: 1,
      CatalogFilter.never: 0,
      CatalogFilter.neutral: 1,
      CatalogFilter.unrated: 2,
    });

    final List<CatalogRow> unrated = buildCatalog(
      products: allProducts,
      verdicts: allVerdicts,
      myId: 'me',
      space: Space.personal,
      manifest: null,
      filter: CatalogFilter.unrated,
    );
    expect(
      unrated.map((CatalogRow row) => row.product.name).toSet(),
      <String>{'Gamma', 'Delta'},
    );
  });

  test('search is tokenized, case-insensitive, matches notes and folds ё to е', () {
    final List<Product> searchProducts = <Product>[
      _product('yogurt', 'Йогурт клубничный', day1),
      _product('honey', 'Мёд липовый', day1),
      _product('kefir', 'Кефир', day1),
    ];
    final List<Verdict> searchVerdicts = <Verdict>[
      _verdict('yogurt', value: VerdictValue.buy, note: 'вкусно дома', updatedAt: day2),
      _verdict('honey', value: VerdictValue.buy, note: 'для чая', updatedAt: day2),
      _verdict('kefir', value: VerdictValue.never, note: 'для окрошки', updatedAt: day2),
    ];

    List<String> search(String query) => buildCatalog(
      products: searchProducts,
      verdicts: searchVerdicts,
      myId: 'me',
      space: Space.personal,
      manifest: null,
      query: query,
    ).map((CatalogRow row) => row.product.name).toList();

    expect(search('йогурт дома'), <String>['Йогурт клубничный']);
    expect(search('ДОМА йогурт'), <String>['Йогурт клубничный']);
    expect(search('мед'), <String>['Мёд липовый']);
    expect(search('окрошки'), <String>['Кефир']);
    expect(search('йогурт окрошка'), isEmpty);
    expect(search('  '), hasLength(3));
  });
}
