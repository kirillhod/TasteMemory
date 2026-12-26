import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import '../files/device_identity.dart';
import '../gtin/gtin.dart';
import '../models/models.dart';
import '../sync_core/export_format.dart';
import '../sync_core/invite.dart';
import '../sync_core/merge.dart';
import '../reminders/reminder_window.dart';
import '../sync_core/photo_hash.dart';
import 'active_shopping.dart';
import 'setting_keys.dart';

part 'repository/repository_core.dart';
part 'repository/repository_groups.dart';
part 'repository/repository_products.dart';
part 'repository/repository_verdicts.dart';
part 'repository/repository_export_import.dart';
part 'repository/repository_shopping.dart';

/// Result of a dry-run import preview (nothing is written to the database).
class ImportPreview {
  const ImportPreview({
    required this.bundle,
    required this.newProducts,
    required this.updatedProducts,
    required this.newVerdicts,
    required this.updatedVerdicts,
    required this.unchangedVerdicts,
    required this.newAuthors,
    required this.changedAliases,
    required this.createsGroup,
    required this.mergesForeignGroup,
    this.newShoppingLists = 0,
    this.updatedShoppingLists = 0,
    this.newShoppingItems = 0,
    this.updatedShoppingItems = 0,
  });

  final ExportBundle bundle;
  final int newProducts;
  final int updatedProducts;
  final int newVerdicts;
  final int updatedVerdicts;
  final int unchangedVerdicts;
  final int newAuthors;
  final int changedAliases;
  final int newShoppingLists;
  final int updatedShoppingLists;
  final int newShoppingItems;
  final int updatedShoppingItems;

  /// No local group yet: the imported manifest will be adopted (me → owner).
  final bool createsGroup;

  /// A group manifest exists locally and the bundle belongs to another group.
  final bool mergesForeignGroup;

  int get totalVerdicts => newVerdicts + updatedVerdicts + unchangedVerdicts;

  bool get isGroup => bundle.exportKind == ExportKind.group;
}

/// Counts of what an import actually changed.
class ImportResult {
  const ImportResult({
    required this.productsAdded,
    required this.productsUpdated,
    required this.verdictsAdded,
    required this.verdictsUpdated,
    required this.authorsAdded,
    required this.aliasesChanged,
    required this.groupCreated,
    required this.groupMerged,
    this.shoppingListsChanged = 0,
    this.shoppingItemsChanged = 0,
  });

  final int productsAdded;
  final int productsUpdated;
  final int verdictsAdded;
  final int verdictsUpdated;
  final int authorsAdded;
  final int aliasesChanged;
  final bool groupCreated;
  final bool groupMerged;
  final int shoppingListsChanged;
  final int shoppingItemsChanged;
}

/// Result of adding a product to a shopping list: either a new line was
/// created or the quantity of an existing line was increased.
class ShoppingAddResult {
  const ShoppingAddResult({required this.item, required this.created});

  final ShoppingItem item;
  final bool created;
}

/// Sentinel for optional nullable parameters: omitted means "keep existing".
const Object _unsetValue = Object();

/// Single gateway to local data. Everything is local and offline; sync is not
/// implemented in Phase 1 — imports/exports of open JSON bundles are.
///
/// Ownership invariant (§3.1): methods that write verdicts never take an
/// author id — they always write as the current profile ("me"). Other authors'
/// verdicts can only enter through [importBundle].
class TasteMemoryRepository extends _RepositoryCore
    with _GroupOps, _ProductOps, _VerdictOps, _ExportOps, _ShoppingOps {
  TasteMemoryRepository(
    super.db, {
    super.clock,
    super.docsDirectory,
    super.deviceIdentity,
  });

  static String? photoHashForPath(String? path) => _RepositoryCore.photoHashForPath(path);

  static List<GroupManifest> manifestsFromSettings(Map<String, String> s) =>
      _manifestsFromSettings(s);

  static String? activeGroupIdFromSettings(Map<String, String> s) =>
      _activeGroupIdFromSettings(s);
}
