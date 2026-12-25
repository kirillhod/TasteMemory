import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../models/models.dart';

part 'app_database.g.dart';

/// Catalog products. [ref] is the product key: GTIN-14 when [gtin] is set,
/// otherwise the manual product's [localId] UUID (invariant 4).
@DataClassName('ProductRow')
class Products extends Table {
  TextColumn get ref => text()();
  TextColumn get localId => text()();
  TextColumn get gtin => text().nullable()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get photoHash => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get ingredients => text().nullable()();
  TextColumn get allergens => text().nullable()();
  TextColumn get quantity => text().nullable()();
  TextColumn get categories => text().nullable()();
  TextColumn get manufacturer => text().nullable()();
  TextColumn get origin => text().nullable()();
  TextColumn get source => textEnum<ProductSource>()();

  /// Set once the user edited the product by hand (ADR-041).
  BoolColumn get userEdited => boolean().withDefault(const Constant(false))();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{ref};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{gtin},
  ];
}

/// Verdicts of all authors (mine and family) + tombstones.
///
/// A row is never deleted: deletion sets [deleted] and bumps [version].
/// [version] is monotonic within one author (invariant 7).
@DataClassName('VerdictRow')
class Verdicts extends Table {
  TextColumn get authorId => text()();
  TextColumn get productRef =>
      text().references(Products, #ref, onDelete: KeyAction.cascade)();
  TextColumn get space => textEnum<Space>()();

  /// Group id for group-space verdicts; '' for personal verdicts (ADR-031).
  TextColumn get groupId => text().withDefault(const Constant(''))();
  TextColumn get value => textEnum<VerdictValue>()();
  IntColumn get stars => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{authorId, productRef, space, groupId};
}

/// Auxiliary barcodes bound to a product: weighted codes (prefix 2) and extras.
@DataClassName('CodeRow')
class ProductCodes extends Table {
  TextColumn get code => text()();
  TextColumn get productRef =>
      text().references(Products, #ref, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<CodeKind>()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{code};
}

/// "На пробу" queue (device owner's personal queue, never exported).
@DataClassName('TryRow')
class TryItems extends Table {
  TextColumn get productRef =>
      text().references(Products, #ref, onDelete: KeyAction.cascade)();
  DateTimeColumn get addedAt => dateTime()();
  TextColumn get status => textEnum<TryStatus>()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{productRef};
}

/// Profiles of me and of family authors whose data arrived by import.
/// Per-group freshness lives in [GroupFreshness], not here.
@DataClassName('AuthorRow')
class KnownAuthors extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get emoji => text().withDefault(const Constant('🙂'))();

  /// Optional custom avatar (small JPEG data URI), shared via exports.
  TextColumn get avatar => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Local key-value settings (profile, reminder window, manifest JSON, flags).
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}

/// When data of a foreign author last arrived in a specific group (ADR-034).
/// Freshness is per-group: families and friends must not share one timestamp.
@DataClassName('GroupFreshnessRow')
class GroupFreshness extends Table {
  TextColumn get groupId => text()();
  TextColumn get authorId => text()();
  DateTimeColumn get lastReceivedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{groupId, authorId};
}

/// Shopping lists (S9/ADR-035). Personal lists (`space == personal`,
/// `group_id == ''`) never leave the device; group lists live per group.
@DataClassName('ShoppingListRow')
class ShoppingLists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get space => textEnum<Space>()();
  TextColumn get groupId => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Lines of shopping lists: always a catalog product (`product_ref`) + quantity.
/// [takenQty] is local-only shopping progress (never exported/synced).
@DataClassName('ShoppingItemRow')
class ShoppingListItems extends Table {
  TextColumn get id => text()();
  TextColumn get listId =>
      text().references(ShoppingLists, #id, onDelete: KeyAction.cascade)();
  TextColumn get productRef =>
      text().references(Products, #ref, onDelete: KeyAction.restrict)();
  IntColumn get qtyNeeded => integer().withDefault(const Constant(1))();
  TextColumn get unit => text().nullable()();
  TextColumn get assigneeId => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get takenQty => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{listId, productRef},
  ];
}

@DriftDatabase(
  tables: <Type>[
    Products,
    Verdicts,
    ProductCodes,
    TryItems,
    KnownAuthors,
    Settings,
    GroupFreshness,
    ShoppingLists,
    ShoppingListItems,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// In-memory database for tests.
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        // v2: custom avatar (small JPEG data URI) for known authors.
        await m.addColumn(knownAuthors, knownAuthors.avatar);
      }
      if (from < 3) {
        // v3: content-addressed product photo hash (ADR-026).
        await m.addColumn(products, products.photoHash);
      }
      if (from < 4) {
        // v4: multiple groups — group_id becomes part of the verdict key.
        await m.addColumn(verdicts, verdicts.groupId);
        final rows = await customSelect(
          "SELECT value FROM settings WHERE key = 'group_manifest'",
        ).get();
        String groupId = '';
        if (rows.isNotEmpty) {
          try {
            final Object? decoded = jsonDecode(rows.first.data['value'] as String);
            if (decoded is Map) {
              groupId = (decoded['group_id'] as String?) ?? '';
            }
          } on Object {
            // A broken manifest leaves legacy group verdicts in the first group.
          }
        }
        if (groupId.isNotEmpty) {
          await customStatement(
            'UPDATE verdicts SET group_id = ? WHERE space = ?',
            <Object?>[groupId, 'group'],
          );
        }
        await m.alterTable(TableMigration(verdicts));
      }
      if (from < 5) {
        // v5: per-group freshness (ADR-034). Backfill the legacy global
        // last_received_at for every group known on this device.
        await m.createTable(groupFreshness);
        final Set<String> groupIds = <String>{};
        final rows = await customSelect(
          "SELECT key, value FROM settings WHERE key IN ('group_manifests', 'group_manifest')",
        ).get();
        for (final row in rows) {
          try {
            final Object? decoded = jsonDecode(row.data['value'] as String);
            if (decoded is Map) {
              if (row.data['key'] == 'group_manifests') {
                for (final Object? entry in decoded.values) {
                  if (entry is Map && entry['group_id'] is String) {
                    groupIds.add(entry['group_id'] as String);
                  }
                }
              } else if (decoded['group_id'] is String) {
                groupIds.add(decoded['group_id'] as String);
              }
            }
          } on Object {
            // Broken manifest JSON: nothing to backfill for it.
          }
        }
        for (final String groupId in groupIds.where((String id) => id.isNotEmpty)) {
          await customStatement(
            'INSERT OR IGNORE INTO group_freshness (group_id, author_id, last_received_at) '
            'SELECT ?, id, last_received_at FROM known_authors WHERE last_received_at IS NOT NULL',
            <Object?>[groupId],
          );
        }
      }
      if (from < 6) {
        // v6: shopping lists and their items (S9/ADR-035).
        await m.createTable(shoppingLists);
        await m.createTable(shoppingListItems);
      }
      if (from < 7) {
        // v7: Open Food Facts product details shown on the expanded card.
        await m.addColumn(products, products.ingredients);
        await m.addColumn(products, products.allergens);
        await m.addColumn(products, products.quantity);
        await m.addColumn(products, products.categories);
        await m.addColumn(products, products.manufacturer);
        await m.addColumn(products, products.origin);
      }
      if (from < 8) {
        // v8: drop the legacy global author freshness column (GroupFreshness is
        // the only freshness source) and normalize the legacy single-group
        // manifest into the group_manifests map.
        await m.alterTable(TableMigration(knownAuthors));
        final List<QueryRow> legacyRows = await customSelect(
          "SELECT value FROM settings WHERE key = 'group_manifest'",
        ).get();
        String? legacyManifest;
        for (final QueryRow row in legacyRows) {
          final Object? value = row.data['value'];
          if (value is String && value.isNotEmpty) {
            legacyManifest = value;
            break;
          }
        }
        if (legacyManifest != null) {
          final Map<String, Object?> manifests = <String, Object?>{};
          final List<QueryRow> existingRows = await customSelect(
            'SELECT value FROM settings WHERE key = ?',
            variables: <Variable<Object>>[Variable.withString('group_manifests')],
          ).get();
          if (existingRows.isNotEmpty) {
            final Object? value = existingRows.first.data['value'];
            if (value is String) {
              try {
                final Object? decoded = jsonDecode(value);
                if (decoded is Map) {
                  for (final MapEntry<Object?, Object?> entry in decoded.entries) {
                    manifests[entry.key.toString()] = entry.value;
                  }
                }
              } on Object {
                // Broken map: the legacy manifest below can replace it.
              }
            }
          }
          try {
            final Object? decoded = jsonDecode(legacyManifest);
            if (decoded is Map) {
              final Object? groupId = decoded['group_id'];
              if (groupId is String &&
                  groupId.isNotEmpty &&
                  !manifests.containsKey(groupId)) {
                manifests[groupId] = Map<String, Object?>.from(decoded);
              }
            }
          } on Object {
            // Broken legacy manifest: just drop the legacy key.
          }
          if (manifests.isNotEmpty) {
            await customStatement(
              'INSERT INTO settings (key, value) VALUES (?, ?) '
              'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
              <Object?>['group_manifests', jsonEncode(manifests)],
            );
          }
          await customStatement("DELETE FROM settings WHERE key = 'group_manifest'");
        }
      }
      if (from < 9) {
        // v9: syncable group shopping lists (ADR-040): list version + tombstone
        // for lists, tombstone for lines; taken_qty stays local-only.
        // A direct upgrade from v5 or older created these tables above with
        // the current schema, so add a column only when it is really missing.
        Future<Set<String>> columnsOf(String table) async {
          final List<QueryRow> rows =
              await customSelect('PRAGMA table_info($table)').get();
          return rows.map((QueryRow r) => r.data['name'] as String).toSet();
        }

        final Set<String> listColumns = await columnsOf('shopping_lists');
        if (!listColumns.contains('version')) {
          await m.addColumn(shoppingLists, shoppingLists.version);
        }
        if (!listColumns.contains('deleted')) {
          await m.addColumn(shoppingLists, shoppingLists.deleted);
        }
        final Set<String> itemColumns = await columnsOf('shopping_list_items');
        if (!itemColumns.contains('deleted')) {
          await m.addColumn(shoppingListItems, shoppingListItems.deleted);
        }
      }
      if (from < 10) {
        // v10: user-edited product flag (ADR-041). Guarded like v9 because a
        // direct upgrade from older versions creates products with this column.
        final List<QueryRow> rows =
            await customSelect('PRAGMA table_info(products)').get();
        final Set<String> columns =
            rows.map((QueryRow r) => r.data['name'] as String).toSet();
        if (!columns.contains('user_edited')) {
          await m.addColumn(products, products.userEdited);
        }
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// Opens the on-disk database in a background isolate.
LazyDatabase openAppDatabaseFile(File file) =>
    LazyDatabase(() async => NativeDatabase.createInBackground(file));
