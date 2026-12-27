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

/// Local contexts where a product card lives. Device-only, never exported or
/// synced: an explicit origin makes a product visible in that context even
/// without a verdict there (ADR-072, ADR-077). A product may be shared into
/// several contexts.
@DataClassName('ProductOriginRow')
class ProductOrigins extends Table {
  TextColumn get productRef =>
      text().references(Products, #ref, onDelete: KeyAction.cascade)();
  TextColumn get space => textEnum<Space>()();
  TextColumn get groupId => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{productRef, space, groupId};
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
    ProductOrigins,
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

  /// Schema history: v1 was the initial pre-release schema; v2 adds the local
  /// `product_origins` table (ADR-072); v3 makes an origin a (product, context)
  /// pair so one card can live in several contexts (ADR-077). Existing
  /// databases on devices must be upgraded in place: data is never wiped.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        // Idempotent: a fresh 0.46.0 install already created this table while
        // still reporting schema v1.
        await customStatement(
          'CREATE TABLE IF NOT EXISTS "product_origins" ('
          '"product_ref" TEXT NOT NULL REFERENCES "products" ("ref") ON DELETE CASCADE, '
          '"space" TEXT NOT NULL, '
          '"group_id" TEXT NOT NULL DEFAULT \'\', '
          'PRIMARY KEY ("product_ref"))',
        );
      }
      if (from < 3) {
        // v2 -> v3: one origin row per (product, context) instead of a single
        // origin per product. Copy every existing row into the composite-PK
        // table, then swap it in. Safe for both v1 and v2 databases.
        await customStatement(
          'CREATE TABLE IF NOT EXISTS "product_origins_v3" ('
          '"product_ref" TEXT NOT NULL REFERENCES "products" ("ref") ON DELETE CASCADE, '
          '"space" TEXT NOT NULL, '
          '"group_id" TEXT NOT NULL DEFAULT \'\', '
          'PRIMARY KEY ("product_ref", "space", "group_id"))',
        );
        await customStatement(
          'INSERT OR IGNORE INTO "product_origins_v3" ("product_ref", "space", "group_id") '
          'SELECT "product_ref", "space", "group_id" FROM "product_origins"',
        );
        await customStatement('DROP TABLE "product_origins"');
        await customStatement(
          'ALTER TABLE "product_origins_v3" RENAME TO "product_origins"',
        );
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
