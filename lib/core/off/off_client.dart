import 'package:dio/dio.dart';

import '../app_info.dart';

/// Product data from Open Food Facts (ODbL). Only used for async enrichment;
/// the app is fully functional without it (SPEC S3, test case 20).
class OffProduct {
  const OffProduct({
    this.name,
    this.brand,
    this.imageUrl,
    this.ingredients,
    this.allergens,
    this.quantity,
    this.categories,
    this.manufacturer,
    this.origin,
  });

  final String? name;
  final String? brand;
  final String? imageUrl;
  final String? ingredients;
  final String? allergens;
  final String? quantity;
  final String? categories;
  final String? manufacturer;
  final String? origin;
}

class OffClient {
  OffClient({Dio? dio, this.languageCode = 'en'})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://world.openfoodfacts.org',
              connectTimeout: const Duration(seconds: 4),
              receiveTimeout: const Duration(seconds: 6),
              responseType: ResponseType.json,
              headers: const <String, String>{
                'User-Agent': 'TasteMemory/$kAppVersion (Android; personal taste memory)',
              },
            ),
          );

  /// App language code used to pick localized OFF fields (ru/en).
  final String languageCode;

  final Dio _dio;

  /// Languages TasteMemory requests localized OFF fields for.
  static const List<String> _supportedLanguages = <String>['en', 'ru'];

  static String _normalizeLanguage(String code) =>
      _supportedLanguages.contains(code) ? code : 'en';

  static List<String> _languageChain(String code) {
    final String preferred = _normalizeLanguage(code);
    return <String>[
      preferred,
      for (final String other in _supportedLanguages)
        if (other != preferred) other,
    ];
  }

  /// OFF indexes products by their code without leading zeros.
  static String toOffCode(String gtin14) {
    final String stripped = gtin14.replaceFirst(RegExp(r'^0+'), '');
    return stripped.isEmpty ? gtin14 : stripped;
  }

  /// Never throws: network problems, timeouts and bad responses yield `null`.
  Future<OffProduct?> fetchByGtin(String gtin14) async {
    try {
      final List<String> fields = <String>[
        'brands',
        'manufacturers',
        'image_front_small_url',
        'image_front_url',
        'allergens',
        'allergens_tags',
        'quantity',
        'categories_tags',
        'origins',
        'origins_tags',
        'manufacturing_places',
        'countries_tags',
        'status',
      ];
      for (final String base in <String>[
        'product_name',
        'ingredients_text',
        'categories',
      ]) {
        fields.add(base);
        for (final String lang in _supportedLanguages) {
          fields.add('${base}_$lang');
        }
      }
      final Response<dynamic> response = await _dio.get<dynamic>(
        '/api/v2/product/${toOffCode(gtin14)}.json',
        queryParameters: <String, String>{'fields': fields.join(',')},
      );
      final Object? data = response.data;
      if (data is Map) {
        return parseResponse(
          Map<String, dynamic>.from(data),
          languageCode: languageCode,
        );
      }
      return null;
    } on Object {
      return null;
    }
  }

  /// Pure parser, testable without network.
  static OffProduct? parseResponse(
    Map<String, dynamic> json, {
    String languageCode = 'en',
  }) {
    final Object? status = json['status'];
    if (status != 1 && status != '1') {
      return null;
    }
    final Object? product = json['product'];
    if (product is! Map) {
      return null;
    }
    final List<String> chain = _languageChain(languageCode);
    String? localized(String base) {
      for (final String lang in chain) {
        final String? value = _clean(product['${base}_$lang']);
        if (value != null) {
          return value;
        }
      }
      return _clean(product[base]);
    }

    final String? name = localized('product_name');
    final String? brand = _clean(product['brands']);
    final String? image = _clean(product['image_front_small_url']) ?? _clean(product['image_front_url']);
    final String? ingredients = localized('ingredients_text');
    final String? allergens =
        _clean(product['allergens']) ?? _cleanTags(product['allergens_tags']);
    final String? quantity = _clean(product['quantity']);
    final String? categories =
        localized('categories') ?? _cleanTags(product['categories_tags']);
    final String? manufacturer = _clean(product['manufacturers']);
    final String? origin = _clean(product['manufacturing_places']) ??
        _clean(product['origins']) ??
        _cleanTags(product['origins_tags']) ??
        _cleanTags(product['countries_tags']);
    if (name == null &&
        brand == null &&
        image == null &&
        ingredients == null &&
        allergens == null &&
        quantity == null &&
        categories == null &&
        manufacturer == null &&
        origin == null) {
      return null;
    }
    return OffProduct(
      name: name,
      brand: brand,
      imageUrl: image,
      ingredients: ingredients,
      allergens: allergens,
      quantity: quantity,
      categories: categories,
      manufacturer: manufacturer,
      origin: origin,
    );
  }

  /// Turns OFF taxonomy tag lists (`en:milk, en:soya`) into readable text.
  static String? _cleanTags(Object? value) {
    final String? raw = _clean(value);
    if (raw == null) {
      return null;
    }
    final List<String> items = <String>[];
    for (final String part in raw.split(',')) {
      String tag = part.trim();
      if (tag.isEmpty) {
        continue;
      }
      tag = tag.replaceFirst(RegExp(r'^[a-z]{2}(?:-[a-z]{2})?:'), '');
      tag = tag.replaceAll('-', ' ').replaceAll('_', ' ').trim();
      if (tag.isNotEmpty && !items.contains(tag)) {
        items.add(tag);
      }
    }
    return items.isEmpty ? null : items.join(', ');
  }

  static String? _clean(Object? value) {
    if (value is! String) {
      return null;
    }
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
