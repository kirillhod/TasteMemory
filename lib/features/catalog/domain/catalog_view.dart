import 'package:flutter/foundation.dart';

import '../../../core/models/models.dart';
import '../../../core/search/product_search.dart';

/// Filter chips of the catalog (SPEC S1: buy / never / neutral / all + no verdict).
enum CatalogFilter { all, buy, never, neutral, unrated }

/// Sort order of the catalog rows.
enum CatalogSort { nameAsc, recentlyAdded, recentlyRated, myStars }

/// One row of the catalog list: product + my verdict in the active space +
/// aggregate of other (active) family authors.
@immutable
class CatalogRow {
  const CatalogRow({
    required this.product,
    required this.myValue,
    required this.myStars,
    required this.myNote,
    this.myUpdatedAt,
    required this.familyCounts,
    required this.familyAuthors,
    this.searchScore = 0,
  });

  final Product product;
  final VerdictValue? myValue;
  final int? myStars;
  final String? myNote;

  /// When my verdict was last changed (used by the "recently rated" sort).
  final DateTime? myUpdatedAt;

  /// Non-deleted group verdicts of other active authors, by value.
  final Map<VerdictValue, int> familyCounts;

  /// Author ids of those family verdicts (for the avatar stack / tooltip).
  final List<String> familyAuthors;

  /// Relevance for the current non-empty search query (0 without a query).
  final int searchScore;

  int familyCount(VerdictValue value) => familyCounts[value] ?? 0;
}

bool _matchesFilter(VerdictValue? mine, CatalogFilter filter) {
  return switch (filter) {
    CatalogFilter.all => true,
    CatalogFilter.buy => mine == VerdictValue.buy,
    CatalogFilter.never => mine == VerdictValue.never,
    CatalogFilter.neutral => mine == VerdictValue.neutral,
    CatalogFilter.unrated => mine == null,
  };
}

/// Builds the visible catalog for the active [space], search [query],
/// [filter] and [sort]. Pure and synchronous: with ~1000 products it runs in
/// single-digit milliseconds, well under the 200 ms budget (S1).
///
/// [verdicts] must be scoped to the active context: personal rows in Personal,
/// or ONLY the active group's rows when [space] is [Space.group] (ADR-056).
/// [otherVerdictRefs] lists product refs that have opinions in any other
/// space/group. A product is visible here when it has a verdict (including a
/// tombstone) in the active context OR an explicit origin in the active
/// context ([origins], ADR-072/ADR-077; an origin keeps a shared unrated card
/// here even after it gets a verdict in another context). Legacy rows with no
/// origin at all count as Personal only while they have no verdicts anywhere,
/// so they never leak into a group.
List<CatalogRow> buildCatalog({
  required List<Product> products,
  required List<Verdict> verdicts,
  required String myId,
  required Space space,
  required GroupManifest? manifest,
  String query = '',
  CatalogFilter filter = CatalogFilter.all,
  CatalogSort sort = CatalogSort.nameAsc,
  Set<String> otherVerdictRefs = const <String>{},
  Map<String, Set<({Space space, String groupId})>> origins =
      const <String, Set<({Space space, String groupId})>>{},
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

  final ProductSearchQuery search = ProductSearchQuery.parse(query);
  final List<CatalogRow> rows = <CatalogRow>[];

  for (final Product product in products) {
    if (!_isVisibleProduct(
      product,
      knownRefs: knownRefs,
      anyVerdictRefs: anyVerdictRefs,
      origins: origins,
      space: space,
      groupId: manifest?.groupId,
    )) {
      continue;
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
        final bool active =
            member == null || (member.leftAt == null && member.removedAt == null);
        if (active) {
          familyCounts[v.value] = (familyCounts[v.value] ?? 0) + 1;
          familyAuthors.add(v.authorId);
        }
      }
    }

    if (!_matchesFilter(mine?.value, filter)) {
      continue;
    }

    final int? searchScore = search.isEmpty
        ? null
        : search.scoreProduct(product, note: mine?.note);
    if (!search.isEmpty && searchScore == null) {
      continue;
    }

    rows.add(
      CatalogRow(
        product: product,
        myValue: mine?.value,
        myStars: mine?.stars,
        myNote: mine?.note,
        myUpdatedAt: mine?.updatedAt,
        familyCounts: familyCounts,
        familyAuthors: familyAuthors,
        searchScore: searchScore ?? 0,
      ),
    );
  }

  rows.sort((CatalogRow a, CatalogRow b) {
    if (!search.isEmpty && a.searchScore != b.searchScore) {
      return b.searchScore.compareTo(a.searchScore);
    }
    return _compareRows(a, b, sort);
  });
  return rows;
}

/// A product is visible when the active context has a verdict (incl.
/// tombstone) or an explicit origin (creation or share, ADR-077). Otherwise a
/// product with origins elsewhere, or verdicts elsewhere, stays out of this
/// context. Legacy rows without any origin count as Personal only while they
/// have no verdicts anywhere.
bool _isVisibleProduct(
  Product product, {
  required Set<String> knownRefs,
  required Set<String> anyVerdictRefs,
  required Map<String, Set<({Space space, String groupId})>> origins,
  required Space space,
  required String? groupId,
}) {
  if (knownRefs.contains(product.ref)) {
    return true;
  }
  final Set<({Space space, String groupId})>? originsOf = origins[product.ref];
  final bool hasOriginHere =
      originsOf != null &&
      originsOf.any(
        (({Space space, String groupId}) o) =>
            o.space == space && (space == Space.personal || o.groupId == groupId),
      );
  if (hasOriginHere) {
    return true;
  }
  if (originsOf != null && originsOf.isNotEmpty) {
    return false;
  }
  if (anyVerdictRefs.contains(product.ref) || space != Space.personal) {
    return false;
  }
  return true;
}

/// Product refs visible in the active context, using the exact same rule as
/// [buildCatalog]. Used by pickers that must not offer products of another
/// context (shopping add sheet, weight-code binding).
Set<String> visibleProductRefs({
  required List<Product> products,
  required List<Verdict> verdicts,
  required Set<String> otherVerdictRefs,
  Map<String, Set<({Space space, String groupId})>> origins =
      const <String, Set<({Space space, String groupId})>>{},
  required Space space,
  required GroupManifest? manifest,
}) {
  final Set<String> knownRefs = <String>{
    for (final Verdict v in verdicts)
      if (v.space == space) v.productRef,
  };
  final Set<String> anyVerdictRefs = <String>{
    ...otherVerdictRefs,
    for (final Verdict v in verdicts) v.productRef,
  };
  return <String>{
    for (final Product product in products)
      if (_isVisibleProduct(
        product,
        knownRefs: knownRefs,
        anyVerdictRefs: anyVerdictRefs,
        origins: origins,
        space: space,
        groupId: manifest?.groupId,
      ))
        product.ref,
  };
}

/// Counts of rows per filter chip for the current search [rows] (already
/// scoped to the active space and search query; unfiltered by verdict).
Map<CatalogFilter, int> countCatalogFilters(List<CatalogRow> rows) {
  final Map<CatalogFilter, int> counts = <CatalogFilter, int>{
    for (final CatalogFilter filter in CatalogFilter.values) filter: 0,
  };
  for (final CatalogRow row in rows) {
    counts[CatalogFilter.all] = counts[CatalogFilter.all]! + 1;
    final CatalogFilter target = switch (row.myValue) {
      VerdictValue.buy => CatalogFilter.buy,
      VerdictValue.never => CatalogFilter.never,
      VerdictValue.neutral => CatalogFilter.neutral,
      null => CatalogFilter.unrated,
    };
    counts[target] = counts[target]! + 1;
  }
  return counts;
}

int _compareByName(CatalogRow a, CatalogRow b) {
  final int byName = a.product.name.toLowerCase().replaceAll('ё', 'е').compareTo(
    b.product.name.toLowerCase().replaceAll('ё', 'е'),
  );
  if (byName != 0) {
    return byName;
  }
  return a.product.ref.compareTo(b.product.ref);
}

int _compareRows(CatalogRow a, CatalogRow b, CatalogSort sort) {
  return switch (sort) {
    CatalogSort.nameAsc => _compareByName(a, b),
    CatalogSort.recentlyAdded => _compareNullableDateDesc(
      a.product.createdAt,
      b.product.createdAt,
      a,
      b,
    ),
    CatalogSort.recentlyRated => _compareNullableDateDesc(
      a.myUpdatedAt,
      b.myUpdatedAt,
      a,
      b,
    ),
    CatalogSort.myStars => _compareNullableIntDesc(a.myStars, b.myStars, a, b),
  };
}

int _compareNullableDateDesc(DateTime? a, DateTime? b, CatalogRow rowA, CatalogRow rowB) {
  if (a == null && b == null) {
    return _compareByName(rowA, rowB);
  }
  if (a == null) {
    return 1;
  }
  if (b == null) {
    return -1;
  }
  final int byDate = b.compareTo(a);
  return byDate != 0 ? byDate : _compareByName(rowA, rowB);
}

int _compareNullableIntDesc(int? a, int? b, CatalogRow rowA, CatalogRow rowB) {
  if (a == null && b == null) {
    return _compareByName(rowA, rowB);
  }
  if (a == null) {
    return 1;
  }
  if (b == null) {
    return -1;
  }
  final int byValue = b.compareTo(a);
  return byValue != 0 ? byValue : _compareByName(rowA, rowB);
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
