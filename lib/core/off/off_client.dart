import 'package:dio/dio.dart';

/// Product data from Open Food Facts (ODbL). Only used for async enrichment;
/// the app is fully functional without it (SPEC S3, test case 20).
class OffProduct {
  const OffProduct({this.name, this.brand, this.imageUrl});

  final String? name;
  final String? brand;
  final String? imageUrl;
}

class OffClient {
  OffClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://world.openfoodfacts.org',
              connectTimeout: const Duration(seconds: 4),
              receiveTimeout: const Duration(seconds: 6),
              responseType: ResponseType.json,
              headers: const <String, String>{
                'User-Agent': 'TasteMemory/0.5.0 (Android; personal taste memory)',
              },
            ),
          );

  final Dio _dio;

  /// OFF indexes products by their code without leading zeros.
  static String toOffCode(String gtin14) {
    final String stripped = gtin14.replaceFirst(RegExp(r'^0+'), '');
    return stripped.isEmpty ? gtin14 : stripped;
  }

  /// Never throws: network problems, timeouts and bad responses yield `null`.
  Future<OffProduct?> fetchByGtin(String gtin14) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '/api/v2/product/${toOffCode(gtin14)}.json',
        queryParameters: const <String, String>{
          'fields': 'product_name,brands,image_front_small_url,image_front_url,status',
        },
      );
      final Object? data = response.data;
      if (data is Map) {
        return parseResponse(Map<String, dynamic>.from(data));
      }
      return null;
    } on Object {
      return null;
    }
  }

  /// Pure parser, testable without network.
  static OffProduct? parseResponse(Map<String, dynamic> json) {
    final Object? status = json['status'];
    if (status != 1 && status != '1') {
      return null;
    }
    final Object? product = json['product'];
    if (product is! Map) {
      return null;
    }
    final String? name = _clean(product['product_name']);
    final String? brand = _clean(product['brands']);
    final String? image = _clean(product['image_front_small_url']) ?? _clean(product['image_front_url']);
    if (name == null && brand == null && image == null) {
      return null;
    }
    return OffProduct(name: name, brand: brand, imageUrl: image);
  }

  static String? _clean(Object? value) {
    if (value is! String) {
      return null;
    }
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
