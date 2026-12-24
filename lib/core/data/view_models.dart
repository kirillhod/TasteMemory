import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// Everything the product card needs, derived from local streams.
@immutable
class ProductCardData {
  const ProductCardData({
    required this.product,
    required this.verdicts,
    required this.authors,
    required this.aliases,
    required this.inTryQueue,
  });

  final Product product;

  /// All verdict rows of this product, including tombstones.
  final List<Verdict> verdicts;
  final Map<String, AuthorProfile> authors;
  final List<CodeAlias> aliases;
  final bool inTryQueue;

  /// Active (non-deleted) verdict of [authorId] in [space], if any.
  Verdict? verdictOf(String authorId, Space space) => activeVerdict(verdicts, authorId, space);

  static Verdict? activeVerdict(List<Verdict> all, String authorId, Space space) {
    for (final Verdict v in all) {
      if (v.authorId == authorId && v.space == space) {
        return v.deleted ? null : v;
      }
    }
    return null;
  }
}

/// Pending "На пробу" entry joined with its product.
@immutable
class TryQueueItem {
  const TryQueueItem({required this.entry, required this.product});

  final TryEntry entry;
  final Product product;
}
