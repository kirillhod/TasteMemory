part of '../tastememory_repository.dart';

mixin _ShoppingOps on _RepositoryCore, _GroupOps, _ProductOps {
  // ---------------------------------------------------------------------------
  // Shopping lists (S9 / ADR-035; personal lists are device-local)
  // ---------------------------------------------------------------------------

  String? _cleanOptional(String? value) {
    final String? clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }

  List<ShoppingList> _mapShoppingLists(
    Iterable<ShoppingListRow> rows, {
    Space? space,
    String? groupId,
  }) {
    final List<ShoppingList> lists = <ShoppingList>[];
    for (final ShoppingListRow row in rows) {
      if (row.deleted) {
        continue;
      }
      if (space != null && row.space != space) {
        continue;
      }
      if (space == Space.group && groupId != null && row.groupId != groupId) {
        continue;
      }
      lists.add(_shoppingList(row));
    }
    lists.sort((ShoppingList a, ShoppingList b) {
      final int byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
    return lists;
  }

  Stream<List<ShoppingList>> watchShoppingLists({
    Space space = Space.personal,
    String? groupId,
  }) {
    return db
        .select(db.shoppingLists)
        .watch()
        .map((List<ShoppingListRow> rows) =>
            _mapShoppingLists(rows, space: space, groupId: groupId));
  }

  /// Every active shopping list across all spaces/groups (used to resolve the
  /// active shopping trip and the list screen regardless of the current context).
  Stream<List<ShoppingList>> watchAllShoppingLists() {
    return db
        .select(db.shoppingLists)
        .watch()
        .map((List<ShoppingListRow> rows) => _mapShoppingLists(rows));
  }

  Future<void> _ensureCanWriteShoppingList(ShoppingListRow? list) async {
    if (list == null || list.space != Space.group) {
      return;
    }
    await _ensureCanWriteGroup(list.groupId);
  }

  int _compareShoppingItems(ShoppingItem a, ShoppingItem b) {
    final int byOrder = a.sortOrder.compareTo(b.sortOrder);
    if (byOrder != 0) {
      return byOrder;
    }
    final int byDate = a.createdAt.compareTo(b.createdAt);
    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  }

  Stream<List<ShoppingItem>> watchShoppingItems({String? listId}) {
    final Selectable<ShoppingItemRow> query = listId == null
        ? db.select(db.shoppingListItems)
        : (db.select(db.shoppingListItems)..where((t) => t.listId.equals(listId)));
    return query.watch().map((List<ShoppingItemRow> rows) {
      final List<ShoppingItem> items =
          rows.where((ShoppingItemRow r) => !r.deleted).map(_shoppingItem).toList();
      items.sort(_compareShoppingItems);
      return items;
    });
  }

  Future<ShoppingList?> shoppingListById(String id) async {
    final ShoppingListRow? row =
        await (db.select(db.shoppingLists)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null || row.deleted ? null : _shoppingList(row);
  }

  Future<List<ShoppingItem>> shoppingItemsForList(String listId) async {
    final List<ShoppingItemRow> rows = (await (db.select(db.shoppingListItems)
          ..where((t) => t.listId.equals(listId)))
        .get())
        .where((ShoppingItemRow r) => !r.deleted)
        .toList();
    final List<ShoppingItem> items = rows.map(_shoppingItem).toList();
    items.sort(_compareShoppingItems);
    return items;
  }

  Future<ShoppingItem?> shoppingItemForProduct(String listId, String productRef) async {
    final ShoppingItemRow? row = await (db.select(db.shoppingListItems)
          ..where((t) => t.listId.equals(listId) & t.productRef.equals(productRef)))
        .getSingleOrNull();
    return row == null || row.deleted ? null : _shoppingItem(row);
  }

  Future<ShoppingList> createShoppingList({
    required String name,
    Space space = Space.personal,
    String? groupId,
  }) async {
    final String clean = name.trim();
    if (clean.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty shopping list name');
    }
    return db.transaction(() async {
      final DateTime now = _now();
      String gid = '';
      if (space == Space.group) {
        gid = groupId ?? (await readManifest())?.groupId ?? '';
        if (gid.isEmpty) {
          throw StateError('No group yet');
        }
        await _ensureCanWriteGroup(gid);
      }
      final ShoppingList list = ShoppingList(
        id: _uuid.v4(),
        name: clean,
        space: space,
        groupId: gid,
        createdAt: now,
        updatedAt: now,
      );
      await db.into(db.shoppingLists).insert(
        ShoppingListsCompanion.insert(
          id: list.id,
          name: list.name,
          space: list.space,
          groupId: Value<String>(list.groupId),
          createdAt: now,
          updatedAt: now,
        ),
      );
      return list;
    });
  }

  Future<ShoppingList> renameShoppingList(String id, String name) async {
    final String clean = name.trim();
    if (clean.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty shopping list name');
    }
    return db.transaction(() async {
      final ShoppingList? existing = await shoppingListById(id);
      if (existing == null) {
        throw ArgumentError.value(id, 'id', 'unknown shopping list');
      }
      if (existing.space == Space.group) {
        await _ensureCanWriteGroup(existing.groupId);
      }
      final DateTime now = _now();
      final int nextVersion = existing.version + 1;
      await (db.update(db.shoppingLists)..where((t) => t.id.equals(id))).write(
        ShoppingListsCompanion(
          name: Value<String>(clean),
          updatedAt: Value<DateTime>(now),
          version: Value<int>(nextVersion),
        ),
      );
      return existing.copyWith(name: clean, updatedAt: now, version: nextVersion);
    });
  }

  /// Deletes a list. Personal lists are device-local and removed physically
  /// (items cascade). Group lists keep a tombstone (list + its lines) so the
  /// deletion propagates through group sync (ADR-040).
  /// Shopping lists with an active trip on this device (ADR-055). Several
  /// lists can be in progress at once; falls back to the legacy single-id key.
  Future<List<String>> activeShoppingListIds() async =>
      List<String>.of(activeShoppingListIdsFromSettings(await _settingsMap()));

  Future<void> _writeActiveShoppingLists(
    List<String> ids, {
    required String current,
  }) async {
    final String normalized = current.isNotEmpty && ids.contains(current)
        ? current
        : (ids.isEmpty ? '' : ids.last);
    await setSetting(SettingKeys.activeShoppingListIds, encodeActiveShoppingListIds(ids));
    await setSetting(SettingKeys.activeShoppingListId, normalized);
  }

  /// Removes [id] from the active trip set after deletion/group removal.
  Future<void> _dropActiveShoppingList(String id) async {
    final List<String> ids = await activeShoppingListIds();
    if (!ids.remove(id)) {
      return;
    }
    final String current = (await getSetting(SettingKeys.activeShoppingListId)) ?? '';
    await _writeActiveShoppingLists(ids, current: current);
  }

  Future<void> deleteShoppingList(String id) async {
    await db.transaction(() async {
      final ShoppingListRow? row =
          (await (db.select(db.shoppingLists)..where((t) => t.id.equals(id))).getSingleOrNull());
      if (row != null) {
        final DateTime now = _now();
        if (row.space == Space.personal) {
          await (db.delete(db.shoppingLists)..where((t) => t.id.equals(id))).go();
        } else if (!row.deleted) {
          await _ensureCanWriteShoppingList(row);
          await (db.update(db.shoppingLists)..where((t) => t.id.equals(id))).write(
            ShoppingListsCompanion(
              deleted: const Value<bool>(true),
              updatedAt: Value<DateTime>(now),
              version: Value<int>(row.version + 1),
            ),
          );
          final List<ShoppingItemRow> items =
              await (db.select(db.shoppingListItems)..where((t) => t.listId.equals(id))).get();
          for (final ShoppingItemRow item in items) {
            if (item.deleted) {
              continue;
            }
            await (db.update(db.shoppingListItems)..where((t) => t.id.equals(item.id))).write(
              ShoppingListItemsCompanion(
                deleted: const Value<bool>(true),
                updatedAt: Value<DateTime>(now),
                version: Value<int>(item.version + 1),
              ),
            );
          }
        }
      }
      await _dropActiveShoppingList(id);
    });
  }

  Future<void> _resetShoppingProgressRows(String listId) async {
    await (db.update(db.shoppingListItems)..where((t) => t.listId.equals(listId)))
        .write(const ShoppingListItemsCompanion(takenQty: Value<int>(0)));
  }

  /// Starts or resumes a shopping trip on [listId] (ADR-055). Other active
  /// lists stay in progress with their taken marks; already taken marks on this
  /// list are preserved. The list becomes the current scanner target.
  Future<void> startShoppingList(String listId) async {
    await db.transaction(() async {
      final ShoppingList? list = await shoppingListById(listId);
      if (list == null) {
        throw ArgumentError.value(listId, 'listId', 'unknown shopping list');
      }
      if (list.space == Space.group) {
        await _ensureCanWriteGroup(list.groupId);
      }
      final List<String> ids = await activeShoppingListIds();
      ids.remove(listId);
      ids.add(listId);
      await _writeActiveShoppingLists(ids, current: listId);
    });
  }

  /// Finishes only [listId]: removes it from the active set, clears its local
  /// taken progress so it can be reused, and leaves other active lists intact.
  Future<void> finishShoppingList(String listId) async {
    await db.transaction(() async {
      final ShoppingList? list = await shoppingListById(listId);
      if (list != null && list.space == Space.group) {
        await _ensureCanWriteGroup(list.groupId);
      }
      await _resetShoppingProgressRows(listId);
      final List<String> ids = await activeShoppingListIds();
      ids.remove(listId);
      final String current = (await getSetting(SettingKeys.activeShoppingListId)) ?? '';
      await _writeActiveShoppingLists(ids, current: current);
    });
  }

  /// Makes an already active list the scanner target without changing the
  /// active set or progress (used when the user opens that list).
  Future<void> focusShoppingList(String listId) async {
    final ShoppingList? list = await shoppingListById(listId);
    if (list != null && list.space == Space.group) {
      await _ensureCanWriteGroup(list.groupId);
    }
    final List<String> ids = await activeShoppingListIds();
    if (!ids.contains(listId)) {
      return;
    }
    final String current = (await getSetting(SettingKeys.activeShoppingListId)) ?? '';
    if (current == listId) {
      return;
    }
    ids.remove(listId);
    ids.add(listId);
    await _writeActiveShoppingLists(ids, current: listId);
  }

  Future<void> _touchShoppingList(String listId, DateTime now) async {
    await (db.update(db.shoppingLists)..where((t) => t.id.equals(listId))).write(
      ShoppingListsCompanion(updatedAt: Value<DateTime>(now)),
    );
  }

  /// Adds a catalog product to [listId]. If the product is already in the
  /// list, its needed quantity is increased instead of creating a duplicate.
  Future<ShoppingAddResult> addShoppingItem({
    required String listId,
    required String productRef,
    int qtyNeeded = 1,
    String? unit,
    String? assigneeId,
    String? note,
  }) async {
    if (qtyNeeded < 1) {
      throw ArgumentError.value(qtyNeeded, 'qtyNeeded', 'must be >= 1');
    }
    return db.transaction(() async {
      final ShoppingList? list = await shoppingListById(listId);
      if (list == null) {
        throw ArgumentError.value(listId, 'listId', 'unknown shopping list');
      }
      if (list.space == Space.group) {
        await _ensureCanWriteGroup(list.groupId);
      }
      final Product? product = await productByRef(productRef);
      if (product == null) {
        throw ArgumentError.value(productRef, 'productRef', 'unknown product');
      }
      final DateTime now = _now();
      final ShoppingItemRow? existing = await (db.select(db.shoppingListItems)
            ..where((t) => t.listId.equals(listId) & t.productRef.equals(productRef)))
          .getSingleOrNull();
      if (existing != null && existing.deleted) {
        // Re-adding a previously removed line resurrects its tombstone row
        // (the unique key list_id + product_ref stays stable, ADR-040).
        final String? cleanUnit = _cleanOptional(unit);
        await (db.update(db.shoppingListItems)..where((t) => t.id.equals(existing.id))).write(
          ShoppingListItemsCompanion(
            qtyNeeded: Value<int>(qtyNeeded),
            unit: Value<String?>(cleanUnit ?? existing.unit),
            assigneeId: Value<String?>(_cleanOptional(assigneeId) ?? existing.assigneeId),
            note: Value<String?>(_cleanOptional(note) ?? existing.note),
            takenQty: const Value<int>(0),
            deleted: const Value<bool>(false),
            updatedAt: Value<DateTime>(now),
            version: Value<int>(existing.version + 1),
          ),
        );
        await _touchShoppingList(listId, now);
        final ShoppingItemRow row = await (db.select(db.shoppingListItems)
              ..where((t) => t.id.equals(existing.id)))
            .getSingle();
        return ShoppingAddResult(item: _shoppingItem(row), created: false);
      }
      if (existing != null) {
        final int needed = existing.qtyNeeded + qtyNeeded;
        final int taken = existing.takenQty > needed ? needed : existing.takenQty;
        final String? cleanUnit = _cleanOptional(unit);
        await (db.update(db.shoppingListItems)..where((t) => t.id.equals(existing.id))).write(
          ShoppingListItemsCompanion(
            qtyNeeded: Value<int>(needed),
            takenQty: Value<int>(taken),
            unit: existing.unit == null && cleanUnit != null
                ? Value<String?>(cleanUnit)
                : const Value<String?>.absent(),
            updatedAt: Value<DateTime>(now),
            version: Value<int>(existing.version + 1),
          ),
        );
        await _touchShoppingList(listId, now);
        final ShoppingItemRow row = await (db.select(db.shoppingListItems)
              ..where((t) => t.id.equals(existing.id)))
            .getSingle();
        return ShoppingAddResult(item: _shoppingItem(row), created: false);
      }
      final List<ShoppingItemRow> listItems =
          await (db.select(db.shoppingListItems)..where((t) => t.listId.equals(listId))).get();
      int nextOrder = 0;
      for (final ShoppingItemRow row in listItems) {
        if (row.sortOrder >= nextOrder) {
          nextOrder = row.sortOrder + 1;
        }
      }
      final ShoppingItem item = ShoppingItem(
        id: _uuid.v4(),
        listId: listId,
        productRef: productRef,
        qtyNeeded: qtyNeeded,
        unit: _cleanOptional(unit),
        assigneeId: _cleanOptional(assigneeId),
        note: _cleanOptional(note),
        sortOrder: nextOrder,
        takenQty: 0,
        createdAt: now,
        updatedAt: now,
      );
      await db.into(db.shoppingListItems).insert(
        ShoppingListItemsCompanion.insert(
          id: item.id,
          listId: listId,
          productRef: productRef,
          qtyNeeded: Value<int>(item.qtyNeeded),
          unit: Value<String?>(item.unit),
          assigneeId: Value<String?>(item.assigneeId),
          note: Value<String?>(item.note),
          sortOrder: Value<int>(item.sortOrder),
          takenQty: const Value<int>(0),
          createdAt: now,
          updatedAt: now,
          version: const Value<int>(1),
        ),
      );
      await _touchShoppingList(listId, now);
      return ShoppingAddResult(item: item, created: true);
    });
  }

  /// Edits planned item fields. Omitted optional fields keep their values;
  /// passing `null` clears them. Lowering the quantity clamps `takenQty`.
  Future<ShoppingItem> updateShoppingItem({
    required String id,
    int? qtyNeeded,
    Object? unit = _unsetValue,
    Object? note = _unsetValue,
    Object? assigneeId = _unsetValue,
  }) async {
    return db.transaction(() async {
      final ShoppingItemRow? row =
          await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null || row.deleted) {
        throw ArgumentError.value(id, 'id', 'unknown shopping item');
      }
      final ShoppingListRow? listRow = await (db.select(db.shoppingLists)
            ..where((t) => t.id.equals(row.listId)))
          .getSingleOrNull();
      await _ensureCanWriteShoppingList(listRow);
      final int nextQty = qtyNeeded ?? row.qtyNeeded;
      if (nextQty < 1) {
        throw ArgumentError.value(qtyNeeded, 'qtyNeeded', 'must be >= 1');
      }
      final int nextTaken = row.takenQty > nextQty ? nextQty : row.takenQty;
      final DateTime now = _now();
      await (db.update(db.shoppingListItems)..where((t) => t.id.equals(id))).write(
        ShoppingListItemsCompanion(
          qtyNeeded: Value<int>(nextQty),
          unit: identical(unit, _unsetValue)
              ? const Value<String?>.absent()
              : Value<String?>(_cleanOptional(unit as String?)),
          note: identical(note, _unsetValue)
              ? const Value<String?>.absent()
              : Value<String?>(_cleanOptional(note as String?)),
          assigneeId: identical(assigneeId, _unsetValue)
              ? const Value<String?>.absent()
              : Value<String?>(_cleanOptional(assigneeId as String?)),
          takenQty: Value<int>(nextTaken),
          updatedAt: Value<DateTime>(now),
          version: Value<int>(row.version + 1),
        ),
      );
      await _touchShoppingList(row.listId, now);
      final ShoppingItemRow updated = await (db.select(db.shoppingListItems)
            ..where((t) => t.id.equals(id)))
          .getSingle();
      return _shoppingItem(updated);
    });
  }

  /// Local-only shopping progress; never exported/synced (ADR-035).
  Future<ShoppingItem> setShoppingItemTaken(String id, int takenQty) async {
    final ShoppingItemRow? row =
        await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.deleted) {
      throw ArgumentError.value(id, 'id', 'unknown shopping item');
    }
    final ShoppingListRow? listRow = await (db.select(db.shoppingLists)
          ..where((t) => t.id.equals(row.listId)))
        .getSingleOrNull();
    await _ensureCanWriteShoppingList(listRow);
    final int clamped = takenQty < 0 ? 0 : (takenQty > row.qtyNeeded ? row.qtyNeeded : takenQty);
    if (clamped != row.takenQty) {
      await (db.update(db.shoppingListItems)..where((t) => t.id.equals(id))).write(
        ShoppingListItemsCompanion(takenQty: Value<int>(clamped)),
      );
    }
    final ShoppingItemRow updated =
        await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingle();
    return _shoppingItem(updated);
  }

  /// Atomic quick +/- for the taken counter: rapid taps before the UI stream
  /// rebuilds must not overwrite each other with a stale snapshot value.
  Future<ShoppingItem> adjustShoppingItemTaken(String id, int delta) async {
    return db.transaction(() async {
      final ShoppingItemRow? row =
          await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null || row.deleted) {
        throw ArgumentError.value(id, 'id', 'unknown shopping item');
      }
      final ShoppingListRow? listRow = await (db.select(db.shoppingLists)
            ..where((t) => t.id.equals(row.listId)))
          .getSingleOrNull();
      await _ensureCanWriteShoppingList(listRow);
      final int next = (row.takenQty + delta).clamp(0, row.qtyNeeded);
      if (next != row.takenQty) {
        await (db.update(db.shoppingListItems)..where((t) => t.id.equals(id))).write(
          ShoppingListItemsCompanion(takenQty: Value<int>(next)),
        );
      }
      final ShoppingItemRow updated =
          await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingle();
      return _shoppingItem(updated);
    });
  }

  /// Atomic quick +/- for the planned quantity (plan mode).
  Future<ShoppingItem> adjustShoppingItemNeeded(String id, int delta) async {
    return db.transaction(() async {
      final ShoppingItemRow? row =
          await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null || row.deleted) {
        throw ArgumentError.value(id, 'id', 'unknown shopping item');
      }
      final ShoppingListRow? listRow = await (db.select(db.shoppingLists)
            ..where((t) => t.id.equals(row.listId)))
          .getSingleOrNull();
      await _ensureCanWriteShoppingList(listRow);
      final int nextQty = row.qtyNeeded + delta;
      if (nextQty < 1) {
        return _shoppingItem(row);
      }
      final int nextTaken = row.takenQty > nextQty ? nextQty : row.takenQty;
      final DateTime now = _now();
      await (db.update(db.shoppingListItems)..where((t) => t.id.equals(id))).write(
        ShoppingListItemsCompanion(
          qtyNeeded: Value<int>(nextQty),
          takenQty: Value<int>(nextTaken),
          updatedAt: Value<DateTime>(now),
          version: Value<int>(row.version + 1),
        ),
      );
      await _touchShoppingList(row.listId, now);
      final ShoppingItemRow updated =
          await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingle();
      return _shoppingItem(updated);
    });
  }

  /// Removes a line. Personal-list lines are deleted physically (device-local);
  /// group-list lines keep a tombstone so the removal syncs (ADR-040).
  Future<void> removeShoppingItem(String id) async {
    await db.transaction(() async {
      final ShoppingItemRow? row =
          await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null || row.deleted) {
        return;
      }
      final ShoppingListRow? list = await (db.select(db.shoppingLists)
            ..where((t) => t.id.equals(row.listId)))
          .getSingleOrNull();
      await _ensureCanWriteShoppingList(list);
      final DateTime now = _now();
      if (list != null && list.space == Space.group) {
        await (db.update(db.shoppingListItems)..where((t) => t.id.equals(id))).write(
          ShoppingListItemsCompanion(
            deleted: const Value<bool>(true),
            updatedAt: Value<DateTime>(now),
            version: Value<int>(row.version + 1),
          ),
        );
      } else {
        await (db.delete(db.shoppingListItems)..where((t) => t.id.equals(id))).go();
      }
      await _touchShoppingList(row.listId, now);
    });
  }
}
