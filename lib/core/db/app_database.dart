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
  TextColumn get source => textEnum<ProductSource>()();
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
/// [lastReceivedAt] drives the "> 24 h freshness" line on the product card.
@DataClassName('AuthorRow')
class KnownAuthors extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get emoji => text().withDefault(const Constant('🙂'))();

  /// Optional custom avatar (small JPEG data URI), shared via exports.
  TextColumn get avatar => text().nullable()();
  DateTimeColumn get lastReceivedAt => dateTime().nullable()();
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

@DriftDatabase(
  tables: <Type>[Products, Verdicts, ProductCodes, TryItems, KnownAuthors, Settings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// In-memory database for tests.
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 4;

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
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// Opens the on-disk database in a background isolate.
LazyDatabase openAppDatabaseFile(File file) =>
    LazyDatabase(() async => NativeDatabase.createInBackground(file));
