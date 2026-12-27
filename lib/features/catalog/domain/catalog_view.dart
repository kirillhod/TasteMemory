import 'package:flutter/foundation.dart';

import '../../../core/models/models.dart';

/// Filter chips of the catalog (SPEC S1: buy / never / neutral / all).
enum CatalogFilter { all, buy, never, neutral }

/// One row of the catalog list: product + my verdict in the active space +
/// aggregate of other (active) family authors.
@immutable
class CatalogRow {
  const CatalogRow({
    required this.product,
    required this.myValue,
    required this.myStars,
    required this.myNote,
    required this.familyCounts,
    required this.familyAuthors,
  });

  final Product product;
  final VerdictValue? myValue;
  final int? myStars;
  final String? myNote;

  /// Non-deleted group verdicts of other active authors, by value.
  final Map<VerdictValue, int> familyCounts;

  /// Author ids of those family verdicts (for the avatar stack / tooltip).
  final List<String> familyAuthors;

  int familyCount(VerdictValue value) => familyCounts[value] ?? 0;
}

/// Builds the visible catalog for the active [space], search [query] and
/// [filter]. Pure and synchronous: with ~1000 products it runs in single-digit
/// milliseconds, well under the 200 ms budget (S1).
///
/// [verdicts] must be scoped to the active context: personal rows in Personal,
/// or ONLY the active group's rows when [space] is [Space.group] (ADR-056).
/// [otherVerdictRefs] lists product refs that have opinions in any other
/// space/group; they stay hidden here unless they also have a verdict in the
/// active context. Products with no opinions anywhere are visible only in
/// their creation context ([origins], ADR-072): legacy rows without an origin
/// count as Personal so they never leak into a group.
List<CatalogRow> buildCatalog({
  required List<Product> products,
  required List<Verdict> verdicts,
  required String myId,
  required Space space,
  required GroupManifest? manifest,
  String query = '',
  CatalogFilter filter = CatalogFilter.all,
  Set<String> otherVerdictRefs = const <String>{},
  Map<String, ({Space space, String groupId})> origins =
      const <String, ({Space space, String groupId})>{},
}) {
  final Map<String, List<Verdict>> byProduct = <String, List<Verdict>>{};
  final Set<String> knownRefs = <String>{};
  final Set<String> anyVerdictRefs = <String>{...otherVerdictRefs};
  for (final Verdict v in verdicts) {
    anyVerdictRefs.add(v.productRef);
    if (v.space != space) {
      continue;
    }
    // A product stays in the catalog even when only a verdict tombstone
    // remains ("delete verdict" / D2 lock): the catalog row is independent of
    // opinions and is removed only by the explicit "delete product" action.
    knownRefs.add(v.productRef);
    if (v.deleted) {
      continue;
    }
    (byProduct[v.productRef] ??= <Verdict>[]).add(v);
  }

  final String q = query.trim().toLowerCase();
  final List<CatalogRow> rows = <CatalogRow>[];

  for (final Product product in products) {
    // Products with opinions in another space stay out of this space; products
    // with no verdict at all (fresh scan/manual add, shopping-list product)
    // remain visible in "All" so adding a product never hides it.
    if (!knownRefs.contains(product.ref)) {
      if (anyVerdictRefs.contains(product.ref)) {
        continue;
      }
      final ({Space space, String groupId})? origin = origins[product.ref];
      final bool visible = origin == null
          ? space == Space.personal
          : origin.space == space &&
                (space == Space.personal || origin.groupId == manifest?.groupId);
      if (!visible) {
        continue;
      }
    }
    final List<Verdict> list = byProduct[product.ref] ?? const <Verdict>[];

    Verdict? mine;
    final Map<VerdictValue, int> familyCounts = <VerdictValue, int>{};
    final List<String> familyAuthors = <String>[];
    for (final Verdict v in list) {
      if (v.authorId == myId) {
        mine = v;
        continue;
      }
      if (space == Space.group) {
        final GroupMember? member = manifest?.memberById(v.authorId);
        final bool active = member == null || member.leftAt == null;
        if (active) {
          familyCounts[v.value] = (familyCounts[v.value] ?? 0) + 1;
          familyAuthors.add(v.authorId);
        }
      }
    }

    if (filter != CatalogFilter.all) {
      final VerdictValue wanted = switch (filter) {
        CatalogFilter.buy => VerdictValue.buy,
        CatalogFilter.never => VerdictValue.never,
        CatalogFilter.neutral => VerdictValue.neutral,
        CatalogFilter.all => VerdictValue.neutral,
      };
      if (mine?.value != wanted) {
        continue;
      }
    }

    if (q.isNotEmpty) {
      final String haystack = <String>[
        product.name,
        product.brand ?? '',
        product.gtin ?? '',
        product.localId,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) {
        continue;
      }
    }

    rows.add(
      CatalogRow(
        product: product,
        myValue: mine?.value,
        myStars: mine?.stars,
        myNote: mine?.note,
        familyCounts: familyCounts,
        familyAuthors: familyAuthors,
      ),
    );
  }

  rows.sort(
    (CatalogRow a, CatalogRow b) =>
        a.product.name.toLowerCase().compareTo(b.product.name.toLowerCase()),
  );
  return rows;
}

/// Whether opinions of [authorId] are stale: data received more than 24 hours
/// ago. The card shows a freshness line ONLY in that case (S3, test case 11).
bool isStaleAuthor(AuthorProfile? author, DateTime now) {
  final DateTime? receivedAt = author?.lastReceivedAt;
  if (author == null || receivedAt == null) {
    return false;
  }
  return now.difference(receivedAt) > const Duration(hours: 24);
}
