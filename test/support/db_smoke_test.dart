import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';

void main() {
  test('in-memory drift database works on the host (sqlite3 bundled)', () async {
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);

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
  });

  test('v4 -> v5 migration adds per-group freshness and backfills known authors', () async {
    final Directory dir = Directory.systemTemp.createTempSync('tm_mig_v5_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // best-effort cleanup
      }
    });
    final File file = File('${dir.path}/tastememory.sqlite');
    final AppDatabase setup = AppDatabase(openAppDatabaseFile(file));
    await setup.into(setup.settings).insert(
      SettingsCompanion.insert(
        key: 'group_manifests',
        value: jsonEncode(<String, Object>{
          'g1': <String, Object>{'group_id': 'g1', 'name': 'Семья', 'key': 'k', 'members': <Object>[]},
        }),
      ),
    );
    await setup.into(setup.knownAuthors).insert(
      KnownAuthorsCompanion.insert(
        id: 'mom',
        name: 'Мама',
        lastReceivedAt: Value<DateTime?>(DateTime.utc(2026, 12, 24, 12)),
        updatedAt: DateTime.utc(2026, 12, 24, 12),
      ),
    );
    // Simulate a v4 database: drop later tables/columns and lower user_version.
    await setup.customStatement('DROP TABLE group_freshness');
    await setup.customStatement('ALTER TABLE products DROP COLUMN ingredients');
    await setup.customStatement('ALTER TABLE products DROP COLUMN allergens');
    await setup.customStatement('ALTER TABLE products DROP COLUMN quantity');
    await setup.customStatement('ALTER TABLE products DROP COLUMN categories');
    await setup.customStatement('ALTER TABLE products DROP COLUMN manufacturer');
    await setup.customStatement('ALTER TABLE products DROP COLUMN origin');
    await setup.customStatement('PRAGMA user_version = 4');
    await setup.close();

    final AppDatabase reopened = AppDatabase(openAppDatabaseFile(file));
    addTearDown(reopened.close);
    final List<GroupFreshnessRow> rows = await reopened.select(reopened.groupFreshness).get();
    expect(rows, hasLength(1));
    expect(rows.single.groupId, 'g1');
    expect(rows.single.authorId, 'mom');
    expect(rows.single.lastReceivedAt.toUtc(), DateTime.utc(2026, 12, 24, 12));
  });

  test('v6 -> v7 migration adds Open Food Facts detail columns', () async {
    final Directory dir = Directory.systemTemp.createTempSync('tm_mig_v7_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // best-effort cleanup
      }
    });
    final File file = File('${dir.path}/tastememory.sqlite');
    final AppDatabase setup = AppDatabase(openAppDatabaseFile(file));
    await setup.into(setup.products).insert(
      ProductsCompanion.insert(
        ref: '04605825007430',
        localId: '04605825007430',
        gtin: Value<String?>('04605825007430'),
        name: 'Йогурт',
        source: ProductSource.off,
        createdAt: DateTime(2026, 12, 25),
      ),
    );
    // Simulate a v6 database: remove the new columns and lower user_version.
    await setup.customStatement('ALTER TABLE products DROP COLUMN ingredients');
    await setup.customStatement('ALTER TABLE products DROP COLUMN allergens');
    await setup.customStatement('ALTER TABLE products DROP COLUMN quantity');
    await setup.customStatement('ALTER TABLE products DROP COLUMN categories');
    await setup.customStatement('ALTER TABLE products DROP COLUMN manufacturer');
    await setup.customStatement('ALTER TABLE products DROP COLUMN origin');
    await setup.customStatement('PRAGMA user_version = 6');
    await setup.close();

    final AppDatabase reopened = AppDatabase(openAppDatabaseFile(file));
    addTearDown(reopened.close);
    final List<ProductRow> rows = await reopened.select(reopened.products).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Йогурт');
    expect(rows.single.ingredients, isNull);
    expect(rows.single.origin, isNull);
    // New columns are writable after migration.
    const ProductsCompanion patch = ProductsCompanion(ingredients: Value<String?>('Молоко'));
    await (reopened.update(reopened.products)
          ..where((t) => t.ref.equals('04605825007430')))
        .write(patch);
    expect((await reopened.select(reopened.products).getSingle()).ingredients, 'Молоко');
  });

  test('v5 -> v6 migration creates shopping list tables', () async {
    final Directory dir = Directory.systemTemp.createTempSync('tm_mig_v6_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // best-effort cleanup
      }
    });
    final File file = File('${dir.path}/tastememory.sqlite');
    final AppDatabase setup = AppDatabase(openAppDatabaseFile(file));
    await setup.customStatement('DROP TABLE shopping_list_items');
    await setup.customStatement('DROP TABLE shopping_lists');
    await setup.customStatement('ALTER TABLE products DROP COLUMN ingredients');
    await setup.customStatement('ALTER TABLE products DROP COLUMN allergens');
    await setup.customStatement('ALTER TABLE products DROP COLUMN quantity');
    await setup.customStatement('ALTER TABLE products DROP COLUMN categories');
    await setup.customStatement('ALTER TABLE products DROP COLUMN manufacturer');
    await setup.customStatement('ALTER TABLE products DROP COLUMN origin');
    await setup.customStatement('PRAGMA user_version = 5');
    await setup.close();

    final AppDatabase reopened = AppDatabase(openAppDatabaseFile(file));
    addTearDown(reopened.close);
    expect(await reopened.select(reopened.shoppingLists).get(), isEmpty);
    expect(await reopened.select(reopened.shoppingListItems).get(), isEmpty);
  });
}
