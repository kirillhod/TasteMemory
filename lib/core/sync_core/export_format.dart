import 'dart:convert';

import '../gtin/gtin.dart';
import '../models/models.dart';
import 'photo_hash.dart';

/// Why a JSON export could not be accepted. Any of these rejects the WHOLE
/// file before a single row is written (atomic refusal, invariant 5, test 16).
enum ImportProblem {
  brokenJson,
  notAnObject,
  unsupportedFormat,
  newerSchema,
  olderSchema,
  invalidData,
}

/// Specific validation reason behind [ImportProblem.invalidData]. UI maps it
/// to localized text via AppLocalizations; core never carries user strings.
enum ImportIssue {
  missingSchemaVersion,
  parseFailed,
  incompatibleSchema,
  groupMissingManifest,
  groupHasPersonalVerdicts,
  personalBackupHasManifest,
  personalBackupHasGroupVerdicts,
  personalBackupIdentityWithGroups,
  productMissingIdentity,
  productInvalidGtin,
  productInvalidPhotoHash,
  avatarInvalid,
  duplicateProduct,
  authorMissingIdentity,
  duplicateAuthor,
  manifestIncomplete,
  memberMissingIdentity,
  duplicateMember,
  verdictMissingIdentity,
  verdictInvalidVersion,
  verdictInvalidStars,
  verdictUnknownAuthor,
  verdictMissingProduct,
  verdictAuthorNotInManifest,
  duplicateVerdict,
  aliasEmptyCode,
  aliasMissingProduct,
  duplicateAlias,
  archivePhotoHashMismatch,
  groupHasPersonalShoppingLists,
  personalBackupHasShoppingLists,
  shoppingListWrongGroup,
  shoppingListMissingIdentity,
  shoppingListInvalidVersion,
  duplicateShoppingList,
  shoppingItemMissingIdentity,
  shoppingItemMissingList,
  shoppingItemMissingProduct,
  shoppingItemInvalidQty,
  shoppingItemInvalidVersion,
  duplicateShoppingItem,
}

class ImportFormatException implements Exception {
  const ImportFormatException(this.problem, {this.issue, this.detail});

  final ImportProblem problem;
  final ImportIssue? issue;

  /// Technical, non-UI detail for diagnostics/logs (English).
  final String? detail;

  @override
  String toString() {
    final String label = issue == null ? problem.name : '${problem.name}/${issue!.name}';
    return detail == null ? 'ImportFormatException($label)' : 'ImportFormatException($label): $detail';
  }
}

/// Stable JSON encoding with recursively sorted object keys.
///
/// Used for deterministic tie-breaking in merges and for comparing states in
/// commutativity/idempotence tests.
String canonicalJson(Object? value) => jsonEncode(_canonicalize(value));

Object? _canonicalize(Object? value) {
  if (value is Map) {
    final List<String> keys = value.keys.map((Object? k) => k.toString()).toList()
      ..sort();
    return <String, Object?>{
      for (final String key in keys) key: _canonicalize(value[key]),
    };
  }
  if (value is List) {
    return value.map<Object?>(_canonicalize).toList();
  }
  return value;
}

/// Human-readable bundle encoding for files ("подарок базы").
///
/// `photo_path` is device-local and meaningless on another phone (only
/// `photo_hash` is portable, ADR-026/ADR-052), so it is never written out.
String encodeExportBundle(ExportBundle bundle) {
  final ExportBundle portable = bundle.products.any((Product p) => p.photoPath != null)
      ? bundle.copyWith(
          products: bundle.products
              .map((Product p) => p.photoPath == null ? p : p.copyWith(photoPath: null))
              .toList(),
        )
      : bundle;
  return const JsonEncoder.withIndent('  ').convert(portable.toJson());
}

/// Decodes and fully validates a bundle. Pure: no database, no I/O side effects.
ExportBundle decodeExportBundle(String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (error) {
    throw ImportFormatException(ImportProblem.brokenJson, detail: error.message);
  }
  if (decoded is! Map<String, dynamic>) {
    throw const ImportFormatException(ImportProblem.notAnObject);
  }
  return validateExportMap(decoded);
}

/// Validates an already typed bundle without a JSON round-trip.
///
/// Used when exporting an in-memory bundle and when re-validating a bundle
/// handed directly to the repository (import from LAN/tests), so large imports
/// do not pay for serializing every product just to validate it.
void validateExportBundle(ExportBundle bundle) {
  if (bundle.format != kExportFormat) {
    throw const ImportFormatException(ImportProblem.unsupportedFormat);
  }
  final int schema = bundle.schemaVersion;
  if (schema > kSchemaVersion) {
    throw ImportFormatException(
      ImportProblem.newerSchema,
      detail: 'schema $schema, supported $kSchemaVersion',
    );
  }
  if (schema < 1) {
    throw ImportFormatException(ImportProblem.olderSchema, detail: 'schema $schema');
  }
  _validateBundle(bundle);
}

/// Validates the raw map before/after typed deserialization.
ExportBundle validateExportMap(Map<String, dynamic> json) {
  if (json['format'] != kExportFormat) {
    throw const ImportFormatException(ImportProblem.unsupportedFormat);
  }
  final Object? schema = json['schema_version'];
  if (schema is! int) {
    throw const ImportFormatException(
      ImportProblem.invalidData,
      issue: ImportIssue.missingSchemaVersion,
    );
  }
  if (schema > kSchemaVersion) {
    throw ImportFormatException(
      ImportProblem.newerSchema,
      detail: 'schema $schema, supported $kSchemaVersion',
    );
  }
  if (schema < 1) {
    throw ImportFormatException(ImportProblem.olderSchema, detail: 'schema $schema');
  }

  final ExportBundle bundle;
  try {
    bundle = ExportBundle.fromJson(json);
  } on Object catch (error) {
    throw ImportFormatException(
      ImportProblem.invalidData,
      issue: ImportIssue.parseFailed,
      detail: error.toString(),
    );
  }
  validateExportBundle(bundle);
  return bundle;
}

/// Owner profile stored in a personal backup (ADR-048). New backups carry an
/// explicit [ExportBundle.profile]; older backups fall back to the single
/// author of their verdicts/authors when there is exactly one. Returns `null`
/// for group bundles or ambiguous old personal backups.
AuthorProfile? personalBackupOwner(ExportBundle bundle) {
  if (bundle.exportKind != ExportKind.personalBackup) {
    return null;
  }
  final AuthorProfile? saved = bundle.profile;
  if (saved != null) {
    return AuthorProfile(
      id: saved.id,
      name: saved.name,
      emoji: saved.emoji,
      avatar: saved.avatar,
    );
  }
  final Set<String> ids = <String>{
    ...bundle.authors.map((AuthorProfile a) => a.id),
    ...bundle.verdicts.map((Verdict v) => v.authorId),
  };
  if (ids.length != 1) {
    return null;
  }
  final String id = ids.single;
  for (final AuthorProfile author in bundle.authors) {
    if (author.id == id) {
      return AuthorProfile(
        id: author.id,
        name: author.name,
        emoji: author.emoji,
        avatar: author.avatar,
      );
    }
  }
  return AuthorProfile(id: id, name: 'Я');
}

void _validateBundle(ExportBundle bundle) {
  Never fail(ImportIssue issue, [String? detail]) =>
      throw ImportFormatException(ImportProblem.invalidData, issue: issue, detail: detail);

  if (bundle.schemaVersion != kSchemaVersion) {
    fail(ImportIssue.incompatibleSchema, 'schema_version=${bundle.schemaVersion}');
  }
  if (bundle.profile != null && bundle.profile!.schemaVersion != kSchemaVersion) {
    fail(ImportIssue.incompatibleSchema);
  }
  if (bundle.aliases.any((CodeAlias a) => a.schemaVersion != kSchemaVersion) ||
      bundle.products.any((Product p) => p.schemaVersion != kSchemaVersion) ||
      bundle.verdicts.any((Verdict v) => v.schemaVersion != kSchemaVersion) ||
      bundle.authors.any((AuthorProfile a) => a.schemaVersion != kSchemaVersion) ||
      bundle.shoppingLists.any((ShoppingList l) => l.schemaVersion != kSchemaVersion) ||
      bundle.shoppingItems.any((ShoppingItem i) => i.schemaVersion != kSchemaVersion) ||
      (bundle.manifest != null &&
          bundle.manifest!.schemaVersion != kSchemaVersion)) {
    fail(ImportIssue.incompatibleSchema);
  }

  switch (bundle.exportKind) {
    case ExportKind.group:
      if (bundle.manifest == null) {
        fail(ImportIssue.groupMissingManifest);
      }
      if (bundle.verdicts.any((Verdict v) => v.space != Space.group)) {
        // Physical privacy: a group bundle with personal verdicts is malformed.
        fail(ImportIssue.groupHasPersonalVerdicts);
      }
      if (bundle.shoppingLists.any((ShoppingList l) => l.space != Space.group)) {
        fail(ImportIssue.groupHasPersonalShoppingLists);
      }
      if (bundle.shoppingLists.any(
        (ShoppingList l) => l.groupId != bundle.manifest!.groupId,
      )) {
        fail(ImportIssue.shoppingListWrongGroup);
      }
    case ExportKind.personalBackup:
      if (bundle.manifest != null) {
        fail(ImportIssue.personalBackupHasManifest);
      }
      if (bundle.verdicts.any((Verdict v) => v.space != Space.personal)) {
        fail(ImportIssue.personalBackupHasGroupVerdicts);
      }
      if (bundle.shoppingLists.isNotEmpty || bundle.shoppingItems.isNotEmpty) {
        fail(ImportIssue.personalBackupHasShoppingLists);
      }
  }

  // --- Products -------------------------------------------------------------
  final Set<String> productRefs = <String>{};
  for (final Product product in bundle.products) {
    if (product.localId.isEmpty || product.name.trim().isEmpty) {
      fail(ImportIssue.productMissingIdentity, product.localId);
    }
    final String? gtin = product.gtin;
    if (gtin != null) {
      if (gtin.length != 14 ||
          !RegExp(r'^[0-9]{14}$').hasMatch(gtin) ||
          !isValidGtin(gtin)) {
        fail(ImportIssue.productInvalidGtin, product.localId);
      }
    }
    final String? photoHash = product.photoHash;
    if (photoHash != null && !isPhotoHashHex(photoHash)) {
      fail(ImportIssue.productInvalidPhotoHash, product.ref);
    }
    if (!productRefs.add(product.ref)) {
      fail(ImportIssue.duplicateProduct, product.ref);
    }
  }

  // --- Authors --------------------------------------------------------------
  final Set<String> authorIds = <String>{};
  for (final AuthorProfile author in bundle.authors) {
    if (author.id.isEmpty || author.name.trim().isEmpty) {
      fail(ImportIssue.authorMissingIdentity);
    }
    if (author.id.isEmpty || author.name.trim().isEmpty) {
      fail(ImportIssue.authorMissingIdentity);
    }
    if (!isValidAvatarDataUri(author.avatar)) {
      fail(ImportIssue.avatarInvalid, author.id);
    }
    if (!authorIds.add(author.id)) {
      fail(ImportIssue.duplicateAuthor, author.id);
    }
  }
  final AuthorProfile? profile = bundle.profile;
  if (profile != null && (profile.id.isEmpty || profile.name.trim().isEmpty)) {
    fail(ImportIssue.authorMissingIdentity);
  }
  if (profile != null && !isValidAvatarDataUri(profile.avatar)) {
    fail(ImportIssue.avatarInvalid, profile.id);
  }

  // --- Manifest (group) -----------------------------------------------------
  final Set<String> memberIds = <String>{};
  final GroupManifest? manifest = bundle.manifest;
  if (manifest != null) {
    if (manifest.groupId.isEmpty || manifest.key.isEmpty || manifest.name.isEmpty) {
      fail(ImportIssue.manifestIncomplete);
    }
    if (!isValidAvatarDataUri(manifest.avatar)) {
      fail(ImportIssue.avatarInvalid, manifest.groupId);
    }
    for (final GroupMember member in manifest.members) {
      if (member.id.isEmpty || member.name.trim().isEmpty) {
        fail(ImportIssue.memberMissingIdentity);
      }
      if (!isValidAvatarDataUri(member.avatar)) {
        fail(ImportIssue.avatarInvalid, member.id);
      }
      if (!memberIds.add(member.id)) {
        fail(ImportIssue.duplicateMember, member.id);
      }
    }
  }

  // --- Verdicts -------------------------------------------------------------
  final Set<String> verdictKeys = <String>{};
  for (final Verdict verdict in bundle.verdicts) {
    if (verdict.authorId.isEmpty || verdict.productRef.isEmpty) {
      fail(ImportIssue.verdictMissingIdentity);
    }
    if (verdict.version < 1) {
      fail(ImportIssue.verdictInvalidVersion, verdict.productRef);
    }
    if (verdict.stars != null && (verdict.stars! < 1 || verdict.stars! > 5)) {
      fail(ImportIssue.verdictInvalidStars, verdict.productRef);
    }
    if (!authorIds.contains(verdict.authorId)) {
      fail(ImportIssue.verdictUnknownAuthor, verdict.authorId);
    }
    if (!productRefs.contains(verdict.productRef)) {
      fail(ImportIssue.verdictMissingProduct, verdict.productRef);
    }
    if (manifest != null && !memberIds.contains(verdict.authorId)) {
      fail(ImportIssue.verdictAuthorNotInManifest, verdict.authorId);
    }
    if (!verdictKeys.add(
      verdictKey(verdict.authorId, verdict.productRef, verdict.space),
    )) {
      fail(ImportIssue.duplicateVerdict, verdict.productRef);
    }
  }

  // --- Aliases --------------------------------------------------------------
  final Set<String> aliasCodes = <String>{};
  for (final CodeAlias alias in bundle.aliases) {
    if (alias.code.isEmpty) {
      fail(ImportIssue.aliasEmptyCode);
    }
    if (!productRefs.contains(alias.productRef)) {
      fail(ImportIssue.aliasMissingProduct, alias.code);
    }
    if (!aliasCodes.add(alias.code)) {
      fail(ImportIssue.duplicateAlias, alias.code);
    }
  }

  // --- Shopping lists (group bundles only, ADR-040) ------------------------
  final Set<String> listIds = <String>{};
  for (final ShoppingList list in bundle.shoppingLists) {
    if (list.id.isEmpty || list.name.trim().isEmpty) {
      fail(ImportIssue.shoppingListMissingIdentity, list.id);
    }
    if (list.version < 1) {
      fail(ImportIssue.shoppingListInvalidVersion, list.id);
    }
    if (!listIds.add(list.id)) {
      fail(ImportIssue.duplicateShoppingList, list.id);
    }
  }

  final Set<String> itemIds = <String>{};
  final Set<String> itemLineKeys = <String>{};
  for (final ShoppingItem item in bundle.shoppingItems) {
    if (item.id.isEmpty || item.listId.isEmpty || item.productRef.isEmpty) {
      fail(ImportIssue.shoppingItemMissingIdentity, item.id);
    }
    if (!listIds.contains(item.listId)) {
      fail(ImportIssue.shoppingItemMissingList, item.id);
    }
    if (!productRefs.contains(item.productRef)) {
      fail(ImportIssue.shoppingItemMissingProduct, item.productRef);
    }
    if (item.qtyNeeded < 1) {
      fail(ImportIssue.shoppingItemInvalidQty, item.id);
    }
    if (item.version < 1) {
      fail(ImportIssue.shoppingItemInvalidVersion, item.id);
    }
    if (!itemIds.add(item.id)) {
      fail(ImportIssue.duplicateShoppingItem, item.id);
    }
    if (!itemLineKeys.add('${item.listId}|${item.productRef}')) {
      fail(ImportIssue.duplicateShoppingItem, item.id);
    }
  }
}
