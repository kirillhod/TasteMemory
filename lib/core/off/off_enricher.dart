import '../data/tastememory_repository.dart';
import 'off_client.dart';

/// Fire-and-forget Open Food Facts enrichment (S3c).
///
/// Never blocks the UI: the product already exists locally when this runs, and
/// any network problem simply leaves the product as it was (test case 20).
class OffEnricher {
  OffEnricher(this._repository, this._client);

  final TasteMemoryRepository _repository;
  final OffClient _client;

  Future<void> enrich(String productRef) async {
    try {
      final product = await _repository.productByRef(productRef);
      final String? gtin = product?.gtin;
      if (product == null || gtin == null) {
        return;
      }
      final OffProduct? off = await _client.fetchByGtin(gtin);
      if (off == null) {
        return;
      }
      // Re-read: the user might have renamed the product while the request ran.
      final current = await _repository.productByRef(productRef);
      if (current == null) {
        return;
      }
      await _repository.applyOffEnrichment(
        ref: productRef,
        name: off.name,
        brand: off.brand,
        imageUrl: off.imageUrl,
        ingredients: off.ingredients,
        allergens: off.allergens,
        quantity: off.quantity,
        categories: off.categories,
        manufacturer: off.manufacturer,
        origin: off.origin,
        overwriteName: isFallbackName(current.name),
      );
    } on Object {
      // Enrichment must never surface an error to the user.
    }
  }

  /// Legacy generated names are exactly "Товар NNNN"/"Product NNNN"; a user
  /// name like "Product for birthday" must not be treated as a placeholder.
  static final RegExp _legacyGeneratedName = RegExp(
    r'^(?:товар|product)\s+\d+$',
  );

  /// Whether [name] is a generated placeholder that OFF data may replace.
  /// Recognises the current placeholders and legacy "Товар NNNN"/"Product NNNN".
  static bool isFallbackName(String name) {
    final String clean = name.trim().toLowerCase();
    if (clean.isEmpty) {
      return true;
    }
    return clean == 'без названия' ||
        clean == 'untitled' ||
        clean == 'товар' ||
        clean == 'product' ||
        _legacyGeneratedName.hasMatch(clean);
  }
}
