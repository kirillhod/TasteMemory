import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';

void main() {
  test('in-memory drift database works on the host (fresh schema v3)', () async {
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    expect(db.schemaVersion, 3);

    await db.into(db.products).insert(
      ProductsCompanion.insert(
        ref: '04605825007430',
        localId: 'local-1',
        name: 'Йогурт',
        source: ProductSource.off,
        createdAt: DateTime(2026, 12, 24),
      ),
    );
    final List<ProductRow> rows = await db.select(db.products).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Йогурт');

    // One product may live in several contexts (ADR-077).
    await db.into(db.productOrigins).insert(
      ProductOriginsCompanion.insert(
        productRef: '04605825007430',
        space: Space.personal,
      ),
    );
    await db.into(db.productOrigins).insert(
      ProductOriginsCompanion.insert(
        productRef: '04605825007430',
        space: Space.group,
        groupId: const Value<String>('g1'),
      ),
    );
    expect(await db.select(db.productOrigins).get(), hasLength(2));
  });

  test('upgrade from schema v1 creates product_origins v3 without touching data', () async {
    Future<Set<String>> openV1AndListTables({required bool tableAlreadyExists}) async {
      final AppDatabase db = AppDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('CREATE TABLE legacy_data (value TEXT)');
            sqlite.execute("INSERT INTO legacy_data VALUES ('keep me')");
            if (tableAlreadyExists) {
              sqlite.execute(
                'CREATE TABLE "product_origins" ("product_ref" TEXT NOT NULL '
                'PRIMARY KEY, "space" TEXT NOT NULL, "group_id" TEXT NOT NULL DEFAULT \'\')',
              );
            }
            sqlite.execute('PRAGMA user_version = 1');
          },
        ),
      );
      final rows = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      final legacy = await db.customSelect('SELECT value FROM legacy_data').get();
      expect(legacy.single.read<String>('value'), 'keep me');
      await db.close();
      return rows.map((r) => r.read<String>('name')).toSet();
    }

    final Set<String> upgraded = await openV1AndListTables(tableAlreadyExists: false);
    expect(upgraded, contains('product_origins'));
    expect(upgraded, contains('legacy_data'));

    final Set<String> alreadyHadTable = await openV1AndListTables(tableAlreadyExists: true);
    expect(alreadyHadTable, contains('product_origins'));
  });

  test('upgrade from schema v2 keeps origin rows and allows several origins per product', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (sqlite) {
          sqlite.execute('CREATE TABLE "products" ("ref" TEXT NOT NULL PRIMARY KEY)');
          sqlite.execute('INSERT INTO "products" ("ref") VALUES (\'p1\')');
          sqlite.execute(
            'CREATE TABLE "product_origins" ("product_ref" TEXT NOT NULL REFERENCES "products" ("ref") ON DELETE CASCADE, '
            '"space" TEXT NOT NULL, "group_id" TEXT NOT NULL DEFAULT \'\', PRIMARY KEY ("product_ref"))',
          );
          sqlite.execute(
            'INSERT INTO "product_origins" ("product_ref", "space", "group_id") '
            'VALUES (\'p1\', \'personal\', \'\')',
          );
          sqlite.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(db.close);
    final List<ProductOriginRow> kept = await db.select(db.productOrigins).get();
    expect(kept, hasLength(1));
    expect(kept.single.productRef, 'p1');
    expect(kept.single.space, Space.personal);

    await db.into(db.productOrigins).insert(
      ProductOriginsCompanion.insert(
        productRef: 'p1',
        space: Space.group,
        groupId: const Value<String>('g1'),
      ),
    );
    final List<ProductOriginRow> both = await db.select(db.productOrigins).get();
    expect(both, hasLength(2));
  });
}
