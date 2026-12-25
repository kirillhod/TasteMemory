import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show QueryRow, Value;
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
        updatedAt: DateTime.utc(2026, 12, 24, 12),
      ),
    );
    // Simulate a v4 database: restore the legacy freshness column, drop later
    // tables/columns and lower user_version.
    await setup.customStatement('ALTER TABLE known_authors ADD COLUMN last_received_at INTEGER');
    await setup.customStatement(
      "UPDATE known_authors SET last_received_at = ? WHERE id = 'mom'",
      <Object?>[DateTime.utc(2026, 12, 24, 12).millisecondsSinceEpoch ~/ 1000],
    );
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

  test('v7 -> v8 migration drops legacy author freshness and normalizes group_manifest', () async {
    final Directory dir = Directory.systemTemp.createTempSync('tm_mig_v8_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // best-effort cleanup
      }
    });
    final File file = File('${dir.path}/tastememory.sqlite');
    final AppDatabase setup = AppDatabase(openAppDatabaseFile(file));
    await setup.into(setup.knownAuthors).insert(
      KnownAuthorsCompanion.insert(
        id: 'mom',
        name: 'Мама',
        emoji: const Value<String>('👩'),
        updatedAt: DateTime.utc(2026, 12, 25),
      ),
    );
    await setup.into(setup.settings).insert(
      SettingsCompanion.insert(
        key: 'group_manifests',
        value: jsonEncode(<String, Object>{
          'g1': <String, Object>{'group_id': 'g1', 'name': 'Новая', 'key': 'k1', 'members': <Object>[]},
        }),
      ),
    );
    await setup.into(setup.settings).insert(
      SettingsCompanion.insert(
        key: 'group_manifest',
        value: jsonEncode(<String, Object>{
          'group_id': 'g2',
          'name': 'Старая',
          'key': 'k2',
          'members': <Object>[],
        }),
      ),
    );
    // Simulate a v7 database: add the legacy column removed in v8.
    await setup.customStatement('ALTER TABLE known_authors ADD COLUMN last_received_at INTEGER');
    await setup.customStatement(
      "UPDATE known_authors SET last_received_at = ? WHERE id = 'mom'",
      <Object?>[DateTime.utc(2026, 12, 25).millisecondsSinceEpoch ~/ 1000],
    );
    await setup.customStatement('PRAGMA user_version = 7');
    await setup.close();

    final AppDatabase reopened = AppDatabase(openAppDatabaseFile(file));
    addTearDown(reopened.close);
    // Author data survives and the legacy column is gone.
    final List<AuthorRow> authors = await reopened.select(reopened.knownAuthors).get();
    expect(authors.single.id, 'mom');
    expect(authors.single.name, 'Мама');
    expect(authors.single.emoji, '👩');
    final List<QueryRow> columns =
        await reopened.customSelect('PRAGMA table_info(known_authors)').get();
    final Set<Object?> columnNames =
        columns.map((QueryRow r) => r.data['name'] as Object?).toSet();
    expect(columnNames, isNot(contains('last_received_at')));
    // Both manifests now live in group_manifests; the legacy key is removed.
    final List<SettingRow> settings = await reopened.select(reopened.settings).get();
    final Map<String, String> byKey = <String, String>{
      for (final SettingRow row in settings) row.key: row.value,
    };
    expect(byKey.containsKey('group_manifest'), isFalse);
    final Map<String, dynamic> manifests =
        Map<String, dynamic>.from(jsonDecode(byKey['group_manifests']!) as Map);
    expect(manifests.keys.toSet(), <String>{'g1', 'g2'});
    expect((manifests['g2'] as Map)['name'], 'Старая');
  });

  test('v8 -> v9 migration adds shopping list version/tombstone columns and keeps rows', () async {
    final Directory dir = Directory.systemTemp.createTempSync('tm_mig_v9_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // best-effort cleanup
      }
    });
    final File file = File('${dir.path}/tastememory.sqlite');
    final AppDatabase setup = AppDatabase(openAppDatabaseFile(file));
    final DateTime created = DateTime.utc(2026, 12, 25, 10);
    await setup.into(setup.products).insert(
      ProductsCompanion.insert(
        ref: '04605825007430',
        localId: 'local-1',
        gtin: const Value<String?>('04605825007430'),
        name: 'Йогурт',
        source: ProductSource.off,
        createdAt: created,
      ),
    );
    await setup.into(setup.shoppingLists).insert(
      ShoppingListsCompanion.insert(
        id: 'list-1',
        name: 'Продукты',
        space: Space.group,
        groupId: const Value<String>('g1'),
        createdAt: created,
        updatedAt: created,
      ),
    );
    await setup.into(setup.shoppingListItems).insert(
      ShoppingListItemsCompanion.insert(
        id: 'item-1',
        listId: 'list-1',
        productRef: '04605825007430',
        qtyNeeded: const Value<int>(3),
        takenQty: const Value<int>(1),
        createdAt: created,
        updatedAt: created,
      ),
    );
    // Simulate a v8 database: remove the v9 sync columns and lower user_version.
    await setup.customStatement('ALTER TABLE shopping_lists DROP COLUMN version');
    await setup.customStatement('ALTER TABLE shopping_lists DROP COLUMN deleted');
    await setup.customStatement('ALTER TABLE shopping_list_items DROP COLUMN deleted');
    await setup.customStatement('PRAGMA user_version = 8');
    await setup.close();

    final AppDatabase reopened = AppDatabase(openAppDatabaseFile(file));
    addTearDown(reopened.close);
    final ShoppingListRow list = await reopened.select(reopened.shoppingLists).getSingle();
    expect(list.id, 'list-1');
    expect(list.name, 'Продукты');
    expect(list.version, 1);
    expect(list.deleted, isFalse);
    final ShoppingItemRow item = await reopened.select(reopened.shoppingListItems).getSingle();
    expect(item.qtyNeeded, 3);
    expect(item.takenQty, 1);
    expect(item.deleted, isFalse);
    // The new columns are writable after migration.
    await (reopened.update(reopened.shoppingLists)..where((t) => t.id.equals('list-1')))
        .write(const ShoppingListsCompanion(version: Value<int>(2), deleted: Value<bool>(true)));
    final ShoppingListRow updated = await reopened.select(reopened.shoppingLists).getSingle();
    expect(updated.version, 2);
    expect(updated.deleted, isTrue);
  });

  test('v9 -> v10 migration adds products.user_edited and keeps rows', () async {
    final Directory dir = Directory.systemTemp.createTempSync('tm_mig_v10_');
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
        localId: 'local-1',
        gtin: const Value<String?>('04605825007430'),
        name: 'Йогурт',
        source: ProductSource.off,
        createdAt: DateTime.utc(2026, 12, 25),
      ),
    );
    // Simulate a v9 database: remove the v10 column and lower user_version.
    await setup.customStatement('ALTER TABLE products DROP COLUMN user_edited');
    await setup.customStatement('PRAGMA user_version = 9');
    await setup.close();

    final AppDatabase reopened = AppDatabase(openAppDatabaseFile(file));
    addTearDown(reopened.close);
    final ProductRow product = await reopened.select(reopened.products).getSingle();
    expect(product.name, 'Йогурт');
    expect(product.userEdited, isFalse);
    await (reopened.update(reopened.products)
          ..where((t) => t.ref.equals('04605825007430')))
        .write(const ProductsCompanion(userEdited: Value<bool>(true)));
    expect((await reopened.select(reopened.products).getSingle()).userEdited, isTrue);
  });
}
