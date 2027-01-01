part of '../tastememory_repository.dart';

mixin _ProductOps on _RepositoryCore {
  // ---------------------------------------------------------------------------
  // Catalog products & aliases
  // ---------------------------------------------------------------------------

  Future<Product?> productByRef(String ref) async {
    final ProductRow? row =
        await (db.select(db.products)..where((t) => t.ref.equals(ref))).getSingleOrNull();
    return row == null ? null : _product(row);
  }

  /// Resolves a GTIN-14 or alias code (weighted / extra barcode) to a product.
  Future<String?> lookupProductRef(String code) async {
    final CodeRow? alias =
        await (db.select(db.productCodes)..where((t) => t.code.equals(code))).getSingleOrNull();
    if (alias != null) {
      return alias.productRef;
    }
    final Product? product = await productByRef(code);
    return product?.ref;
  }

  Future<CodeAlias?> aliasByCode(String code) async {
    final CodeRow? row =
        await (db.select(db.productCodes)..where((t) => t.code.equals(code))).getSingleOrNull();
    return _aliasOrNull(row);
  }

  /// Quick add of an unknown product from the scanner (S3c).
  ///
  /// For barcoded goods [gtin14] becomes the product key; for manual goods the
  /// generated UUID is both the key and the local id. Returns the existing
  /// product when the key is already known.
  Future<Product> quickAddProduct({
    String? gtin14,
    required String name,
    String? brand,
    String? photoPath,
  }) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty product name');
    }
    await _ensureCanWriteCurrentContext();
    final DateTime now = _now();
    String? gtin;
    if (gtin14 != null) {
      if (!isValidGtin(gtin14) || gtin14.length != 14) {
        throw ArgumentError.value(gtin14, 'gtin14', 'not a valid GTIN-14');
      }
      gtin = gtin14;
      final Product? existing = await productByRef(gtin);
      if (existing != null) {
        await _ensureProductOrigin(existing.ref);
        return existing;
      }
    }
    final String localId = _uuid.v4();
    final Product product = Product(
      localId: localId,
      gtin: gtin,
      name: cleanName,
      brand: brand?.trim().isEmpty ?? true ? null : brand!.trim(),
      photoPath: photoPath,
      photoHash: _RepositoryCore.photoHashForPath(photoPath),
      source: gtin != null ? ProductSource.off : ProductSource.manual,
      createdAt: now,
      updatedAt: now,
    );
    await db.into(db.products).insert(_productCompanion(product));
    await _ensureProductOrigin(product.ref);
    return product;
  }

  /// Creates a manual product (S8) and optionally binds its first extra code.
  Future<Product> createManualProduct({
    required String name,
    String? brand,
    String? photoPath,
    String? bindCode,
    CodeKind bindKind = CodeKind.extra,
  }) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty product name');
    }
    await _ensureCanWriteCurrentContext();
    return db.transaction(() async {
      final DateTime now = _now();
      final String id = _uuid.v4();
      final String? cleanBrand = brand?.trim().isEmpty ?? true ? null : brand!.trim();
      final Product product = Product(
        localId: id,
        name: cleanName,
        brand: cleanBrand,
        photoPath: photoPath,
        photoHash: _RepositoryCore.photoHashForPath(photoPath),
        source: ProductSource.manual,
        createdAt: now,
        updatedAt: now,
      );
      await db.into(db.products).insert(_productCompanion(product));
      await _ensureProductOrigin(product.ref);
      if (bindCode != null && bindCode.trim().isNotEmpty) {
        await _upsertAlias(
          CodeAlias(
            code: bindCode.trim(),
            productRef: product.ref,
            kind: bindKind,
            createdAt: now,
          ),
        );
      }
      return product;
    });
  }

  Future<void> bindCode({
    required String code,
    required String productRef,
    required CodeKind kind,
  }) async {
    await _ensureCanWriteCurrentContext();
    final Product? product = await productByRef(productRef);
    if (product == null) {
      throw ArgumentError.value(productRef, 'productRef', 'unknown product');
    }
    await _upsertAlias(
      CodeAlias(code: code, productRef: productRef, kind: kind, createdAt: _now()),
    );
  }

  Future<void> _upsertAlias(CodeAlias alias) async {
    await db
        .into(db.productCodes)
        .insertOnConflictUpdate(
          ProductCodesCompanion.insert(
            code: alias.code,
            productRef: alias.productRef,
            kind: alias.kind,
            createdAt: alias.createdAt,
            schemaVersion: Value<int>(alias.schemaVersion),
          ),
        );
  }

  /// Applies OFF enrichment without clobbering user data (async, never blocks UI).
  Future<void> applyOffEnrichment({
    required String ref,
    String? name,
    String? brand,
    String? imageUrl,
    String? ingredients,
    String? allergens,
    String? quantity,
    String? categories,
    String? manufacturer,
    String? origin,
    required bool overwriteName,
  }) async {
    final Product? existing = await productByRef(ref);
    if (existing == null) {
      return;
    }
    // The user took ownership of this card: OFF never overwrites/refills it.
    if (existing.userEdited) {
      return;
    }
    String? cleanOrKeep(String? incoming, String? current) {
      if (incoming == null) {
        return current;
      }
      final String trimmed = incoming.trim();
      return trimmed.isEmpty ? current : trimmed;
    }

    final String nextName =
        overwriteName && name != null && name.trim().isNotEmpty ? name.trim() : existing.name;
    final String? nextBrand = cleanOrKeep(brand, existing.brand);
    final String? nextImage = cleanOrKeep(imageUrl, existing.imageUrl);
    final String? nextIngredients = cleanOrKeep(ingredients, existing.ingredients);
    final String? nextAllergens = cleanOrKeep(allergens, existing.allergens);
    final String? nextQuantity = cleanOrKeep(quantity, existing.quantity);
    final String? nextCategories = cleanOrKeep(categories, existing.categories);
    final String? nextManufacturer = cleanOrKeep(manufacturer, existing.manufacturer);
    final String? nextOrigin = cleanOrKeep(origin, existing.origin);
    if (nextName == existing.name &&
        nextBrand == existing.brand &&
        nextImage == existing.imageUrl &&
        nextIngredients == existing.ingredients &&
        nextAllergens == existing.allergens &&
        nextQuantity == existing.quantity &&
        nextCategories == existing.categories &&
        nextManufacturer == existing.manufacturer &&
        nextOrigin == existing.origin) {
      return;
    }
    final Product updated = existing.copyWith(
      name: nextName,
      brand: nextBrand,
      imageUrl: nextImage,
      ingredients: nextIngredients,
      allergens: nextAllergens,
      quantity: nextQuantity,
      categories: nextCategories,
      manufacturer: nextManufacturer,
      origin: nextOrigin,
      updatedAt: _now(),
    );
    await db.into(db.products).insertOnConflictUpdate(_productCompanion(updated));
  }

  /// Edits product info and all characteristics (name, brand, photo, composition
  /// and details). Never changes the product key. Omitted optional fields keep
  /// their current values; pass `null` or a blank string to clear. Any call
  /// marks the product as user-edited, so OFF enrichment stops touching it.
  Future<Product> updateProduct({
    required String ref,
    required String name,
    Object? brand = _unsetValue,
    Object? photoPath = _unsetValue,
    Object? ingredients = _unsetValue,
    Object? allergens = _unsetValue,
    Object? quantity = _unsetValue,
    Object? categories = _unsetValue,
    Object? manufacturer = _unsetValue,
    Object? origin = _unsetValue,
  }) async {
    await _ensureCanWriteCurrentContext();
    final Product? existing = await productByRef(ref);
    if (existing == null) {
      throw ArgumentError.value(ref, 'ref', 'unknown product');
    }
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty product name');
    }
    String? cleanOrKeep(Object? raw, String? current) {
      if (identical(raw, _unsetValue)) {
        return current;
      }
      final String? value = raw as String?;
      if (value == null || value.trim().isEmpty) {
        return null;
      }
      return value.trim();
    }

    final String? nextPhoto = identical(photoPath, _unsetValue) ? existing.photoPath : photoPath as String?;
    final String? nextPhotoHash = nextPhoto == existing.photoPath
        ? existing.photoHash ?? _RepositoryCore.photoHashForPath(nextPhoto)
        : _RepositoryCore.photoHashForPath(nextPhoto);
    final String? previousPhoto = existing.photoPath;
    final Product updated = existing.copyWith(
      name: cleanName,
      brand: cleanOrKeep(brand, existing.brand),
      photoPath: nextPhoto,
      photoHash: nextPhotoHash,
      ingredients: cleanOrKeep(ingredients, existing.ingredients),
      allergens: cleanOrKeep(allergens, existing.allergens),
      quantity: cleanOrKeep(quantity, existing.quantity),
      categories: cleanOrKeep(categories, existing.categories),
      manufacturer: cleanOrKeep(manufacturer, existing.manufacturer),
      origin: cleanOrKeep(origin, existing.origin),
      userEdited: true,
      updatedAt: _now(),
    );
    await db.into(db.products).insertOnConflictUpdate(_productCompanion(updated));
    if (previousPhoto != null && previousPhoto.isNotEmpty && previousPhoto != nextPhoto) {
      await _removeOrphanPhoto(previousPhoto);
    }
    return updated;
  }

  /// Deletes the product row and everything attached to it on this device:
  /// all verdicts (including tombstones), bound codes, try-queue entries and
  /// shopping-list lines. Unlike verdict deletion (D3 tombstone), this removes
  /// the catalog product itself; a later group sync/import can bring it back
  /// if another member still has it.
  Future<void> deleteProduct(String ref) async {
    final Product? existing = await productByRef(ref);
    if (existing == null) {
      throw ArgumentError.value(ref, 'ref', 'unknown product');
    }
    await db.transaction(() async {
      await (db.delete(db.shoppingListItems)..where((t) => t.productRef.equals(ref))).go();
      await (db.delete(db.tryItems)..where((t) => t.productRef.equals(ref))).go();
      await (db.delete(db.productCodes)..where((t) => t.productRef.equals(ref))).go();
      await (db.delete(db.verdicts)..where((t) => t.productRef.equals(ref))).go();
      await (db.delete(db.productOrigins)..where((t) => t.productRef.equals(ref))).go();
      await (db.delete(db.products)..where((t) => t.ref.equals(ref))).go();
    });
    await _removeOrphanPhoto(existing.photoPath);
  }

  /// Deletes a product only from the active context (ADR-075): removes the
  /// verdict rows of that space/group (all authors, this device only), its
  /// origin if it points to this context, shopping-list lines of this
  /// context's lists and — in Personal — its try-queue entry. The product
  /// metadata, its verdicts in other spaces/groups and their lists stay.
  /// The product row itself is removed physically only when nothing references
  /// it anywhere anymore.
  Future<void> deleteProductInContext(
    String ref, {
    required Space space,
    String? groupId,
  }) async {
    final Product? existing = await productByRef(ref);
    if (existing == null) {
      throw ArgumentError.value(ref, 'ref', 'unknown product');
    }
    final String gid = space == Space.group
        ? (groupId ?? _activeGroupIdFromSettings(await _settingsMap()) ?? '')
        : '';
    if (space == Space.group) {
      await _ensureCanWriteGroup(gid);
    }
    await db.transaction(() async {
      if (space == Space.personal) {
        await (db.delete(db.verdicts)
              ..where(
                (t) =>
                    t.productRef.equals(ref) &
                    t.space.equalsValue(Space.personal),
              ))
            .go();
        await (db.delete(db.productOrigins)
              ..where(
                (t) =>
                    t.productRef.equals(ref) &
                    t.space.equalsValue(Space.personal),
              ))
            .go();
      } else {
        await (db.delete(db.verdicts)
              ..where(
                (t) =>
                    t.productRef.equals(ref) &
                    t.space.equalsValue(Space.group) &
                    t.groupId.equals(gid),
              ))
            .go();
        await (db.delete(db.productOrigins)
              ..where(
                (t) =>
                    t.productRef.equals(ref) &
                    t.space.equalsValue(Space.group) &
                    t.groupId.equals(gid),
              ))
            .go();
      }
      final List<ShoppingListRow> contextLists = await (db.select(db.shoppingLists)
            ..where(
              (t) => space == Space.personal
                  ? t.space.equalsValue(Space.personal)
                  : t.space.equalsValue(Space.group) & t.groupId.equals(gid),
            ))
          .get();
      final Set<String> listIds = contextLists.map((ShoppingListRow l) => l.id).toSet();
      if (listIds.isNotEmpty) {
        await (db.delete(db.shoppingListItems)
              ..where(
                (t) => t.productRef.equals(ref) & t.listId.isIn(listIds),
              ))
            .go();
      }
      if (space == Space.personal) {
        await (db.delete(db.tryItems)..where((t) => t.productRef.equals(ref))).go();
      }

      final List<VerdictRow> verdictsLeft = await (db.select(db.verdicts)
            ..where((t) => t.productRef.equals(ref)))
          .get();
      final List<ProductOriginRow> originsLeft = await (db.select(db.productOrigins)
            ..where((t) => t.productRef.equals(ref)))
          .get();
      final List<ShoppingItemRow> itemsLeft = await (db.select(db.shoppingListItems)
            ..where((t) => t.productRef.equals(ref)))
          .get();
      final List<TryRow> tryLeft = await (db.select(db.tryItems)
            ..where((t) => t.productRef.equals(ref)))
          .get();
      if (verdictsLeft.isEmpty &&
          originsLeft.isEmpty &&
          itemsLeft.isEmpty &&
          tryLeft.isEmpty) {
        await (db.delete(db.productCodes)..where((t) => t.productRef.equals(ref))).go();
        await (db.delete(db.products)..where((t) => t.ref.equals(ref))).go();
        await _removeOrphanPhoto(existing.photoPath);
      }
    });
  }

  /// Batch form of [deleteProductInContext] in one transaction; unknown refs
  /// are ignored. Returns how many existing products were touched.
  Future<int> deleteProductsInContext(
    Iterable<String> refs, {
    required Space space,
    String? groupId,
  }) async {
    final List<String> unique = refs.toSet().toList(growable: false);
    if (unique.isEmpty) {
      return 0;
    }
    final String gid = space == Space.group
        ? (groupId ?? _activeGroupIdFromSettings(await _settingsMap()) ?? '')
        : '';
    if (space == Space.group) {
      await _ensureCanWriteGroup(gid);
    }
    final List<List<String>> chunks = <List<String>>[
      for (int i = 0; i < unique.length; i += 400)
        unique.sublist(i, i + 400 > unique.length ? unique.length : i + 400),
    ];
    final Set<String> removedPhotos = <String>{};
    int touched = 0;
    await db.transaction(() async {
      final List<ProductRow> existing = <ProductRow>[];
      for (final List<String> chunk in chunks) {
        existing.addAll(
          await (db.select(db.products)..where((t) => t.ref.isIn(chunk))).get(),
        );
      }
      touched = existing.length;
      if (touched == 0) {
        return;
      }
      final List<ShoppingListRow> contextLists = await (db.select(db.shoppingLists)
            ..where(
              (t) => space == Space.personal
                  ? t.space.equalsValue(Space.personal)
                  : t.space.equalsValue(Space.group) & t.groupId.equals(gid),
            ))
          .get();
      final List<String> listIds =
          contextLists.map((ShoppingListRow l) => l.id).toList(growable: false);
      for (final List<String> chunk in chunks) {
        if (space == Space.personal) {
          await (db.delete(db.verdicts)
                ..where(
                  (t) => t.productRef.isIn(chunk) & t.space.equalsValue(Space.personal),
                ))
              .go();
          await (db.delete(db.productOrigins)
                ..where(
                  (t) => t.productRef.isIn(chunk) & t.space.equalsValue(Space.personal),
                ))
              .go();
          await (db.delete(db.tryItems)..where((t) => t.productRef.isIn(chunk))).go();
        } else {
          await (db.delete(db.verdicts)
                ..where(
                  (t) =>
                      t.productRef.isIn(chunk) &
                      t.space.equalsValue(Space.group) &
                      t.groupId.equals(gid),
                ))
              .go();
          await (db.delete(db.productOrigins)
                ..where(
                  (t) =>
                      t.productRef.isIn(chunk) &
                      t.space.equalsValue(Space.group) &
                      t.groupId.equals(gid),
                ))
              .go();
        }
        if (listIds.isNotEmpty) {
          for (int i = 0; i < listIds.length; i += 400) {
            final List<String> listChunk = listIds.sublist(
              i,
              i + 400 > listIds.length ? listIds.length : i + 400,
            );
            await (db.delete(db.shoppingListItems)
                  ..where((t) => t.productRef.isIn(chunk) & t.listId.isIn(listChunk)))
                .go();
          }
        }
      }
      final Set<String> referenced = <String>{};
      for (final List<String> chunk in chunks) {
        for (final VerdictRow row in await (db.select(db.verdicts)
              ..where((t) => t.productRef.isIn(chunk)))
            .get()) {
          referenced.add(row.productRef);
        }
        for (final ProductOriginRow row in await (db.select(db.productOrigins)
              ..where((t) => t.productRef.isIn(chunk)))
            .get()) {
          referenced.add(row.productRef);
        }
        for (final ShoppingItemRow row in await (db.select(db.shoppingListItems)
              ..where((t) => t.productRef.isIn(chunk)))
            .get()) {
          referenced.add(row.productRef);
        }
        for (final TryRow row in await (db.select(db.tryItems)
              ..where((t) => t.productRef.isIn(chunk)))
            .get()) {
          referenced.add(row.productRef);
        }
      }
      final List<String> orphanRefs = <String>[
        for (final ProductRow row in existing)
          if (!referenced.contains(row.ref)) row.ref,
      ];
      for (int i = 0; i < orphanRefs.length; i += 400) {
        final List<String> chunk = orphanRefs.sublist(
          i,
          i + 400 > orphanRefs.length ? orphanRefs.length : i + 400,
        );
        await (db.delete(db.productCodes)..where((t) => t.productRef.isIn(chunk))).go();
        await (db.delete(db.products)..where((t) => t.ref.isIn(chunk))).go();
      }
      for (final ProductRow row in existing) {
        if (!referenced.contains(row.ref)) {
          final String? path = row.photoPath;
          if (path != null && path.isNotEmpty) {
            removedPhotos.add(path);
          }
        }
      }
    });
    for (final String path in removedPhotos) {
      await _removeOrphanPhoto(path);
    }
    return touched;
  }

  /// Best-effort cleanup for a photo file picked/compressed in a form but never
  /// saved (or replaced before saving): deletes the file only when no product
  /// row references it.
  Future<void> discardUnreferencedPhoto(String? photoPath) => _removeOrphanPhoto(photoPath);

  Future<void> _removeOrphanPhoto(String? photoPath) async {
    if (photoPath == null || photoPath.isEmpty) {
      return;
    }
    final List<ProductRow> remaining =
        await (db.select(db.products)..where((t) => t.photoPath.equals(photoPath))).get();
    if (remaining.isEmpty) {
      try {
        final File file = File(photoPath);
        if (file.existsSync()) {
          file.deleteSync();
        }
      } on Object {
        // Orphan photo cleanup is best-effort; the DB row is already gone.
      }
    }
  }

  /// Explicit merge of two manual duplicates (D4, S8).
  ///
  /// All verdicts of all authors, aliases and the try-queue entry are moved to
  /// [keepRef]. If the same author has verdicts on both products in the same
  /// space, the one with the higher version wins (versions stay per author).
  Future<Product> mergeProducts({required String keepRef, required String dropRef}) async {
    if (keepRef == dropRef) {
      throw ArgumentError('Cannot merge a product into itself');
    }
    await _ensureCanWriteCurrentContext();
    String? orphanPhotoPath;
    final Product merged = await db.transaction(() async {
      final Product? keep = await productByRef(keepRef);
      final Product? drop = await productByRef(dropRef);
      if (keep == null || drop == null) {
        throw ArgumentError('Both products must exist to merge');
      }
      if (keep.gtin != null || drop.gtin != null) {
        throw ArgumentError('Only manual duplicates (without GTIN) can be merged');
      }

      // Verdicts: remap or resolve per (author, space, group).
      final List<VerdictRow> dropVerdicts =
          await (db.select(db.verdicts)..where((t) => t.productRef.equals(dropRef))).get();
      // A merge rewrites verdicts, shopping lines and origins of the dropped
      // product in every context it lives in (ADR-077: read-only groups must
      // stay untouched). Refuse when I cannot write to any affected group.
      final Set<String> affectedGroups = <String>{
        for (final VerdictRow row in dropVerdicts)
          if (row.space == Space.group && row.groupId.isNotEmpty) row.groupId,
      };
      final List<ProductOriginRow> dropOrigins =
          await (db.select(db.productOrigins)..where((t) => t.productRef.equals(dropRef))).get();
      for (final ProductOriginRow origin in dropOrigins) {
        if (origin.space == Space.group && origin.groupId.isNotEmpty) {
          affectedGroups.add(origin.groupId);
        }
      }
      final List<String> dropListIds = (await (db.select(db.shoppingListItems)
            ..where((t) => t.productRef.equals(dropRef)))
          .get())
          .map((ShoppingItemRow row) => row.listId)
          .toList();
      if (dropListIds.isNotEmpty) {
        final List<ShoppingListRow> lists = await (db.select(db.shoppingLists)
              ..where((t) => t.id.isIn(dropListIds) & t.space.equalsValue(Space.group)))
            .get();
        for (final ShoppingListRow list in lists) {
          if (list.groupId.isNotEmpty) {
            affectedGroups.add(list.groupId);
          }
        }
      }
      for (final String groupId in affectedGroups) {
        await _ensureCanWriteGroup(groupId);
      }
      for (final VerdictRow row in dropVerdicts) {
        final Verdict moving = _verdict(row);
        final String gid = row.groupId;
        final Verdict? existing = await _verdictByKey(moving.authorId, keepRef, moving.space, gid);
        if (existing == null) {
          await (db.update(db.verdicts)..where(
                (t) =>
                    t.authorId.equals(moving.authorId) &
                    t.productRef.equals(dropRef) &
                    t.space.equalsValue(moving.space) &
                    t.groupId.equals(gid),
              ))
              .write(VerdictsCompanion(productRef: Value<String>(keepRef)));
        } else {
          // Same author, space, group and (after the merge) product: the
          // higher version wins, exactly like a sync merge of one author.
          final Verdict winner = mergeVerdict(
            existing,
            moving.copyWith(productRef: keepRef),
          )!;
          await db.into(db.verdicts).insertOnConflictUpdate(
            _verdictCompanion(winner, groupId: gid),
          );
          await (db.delete(db.verdicts)..where(
                (t) =>
                    t.authorId.equals(moving.authorId) &
                    t.productRef.equals(dropRef) &
                    t.space.equalsValue(moving.space) &
                    t.groupId.equals(gid),
              ))
              .go();
        }
      }

      // Aliases (extra / weighted codes) follow the kept product.
      await (db.update(db.productCodes)..where((t) => t.productRef.equals(dropRef)))
          .write(ProductCodesCompanion(productRef: Value<String>(keepRef)));

      // Try queue: merge, preferring a pending entry and the earliest date.
      final TryRow? keepTry =
          await (db.select(db.tryItems)..where((t) => t.productRef.equals(keepRef))).getSingleOrNull();
      final TryRow? dropTry =
          await (db.select(db.tryItems)..where((t) => t.productRef.equals(dropRef))).getSingleOrNull();
      if (dropTry != null && keepTry == null) {
        await (db.update(db.tryItems)..where((t) => t.productRef.equals(dropRef)))
            .write(TryItemsCompanion(productRef: Value<String>(keepRef)));
      } else if (dropTry != null && keepTry != null) {
        final bool dropPending = dropTry.status == TryStatus.pending;
        final bool keepPending = keepTry.status == TryStatus.pending;
        await (db.delete(db.tryItems)..where((t) => t.productRef.equals(dropRef))).go();
        if (dropPending && !keepPending) {
          await (db.update(db.tryItems)..where((t) => t.productRef.equals(keepRef))).write(
            TryItemsCompanion(
              status: const Value<TryStatus>(TryStatus.pending),
              addedAt: Value<DateTime>(
                dropTry.addedAt.isBefore(keepTry.addedAt) ? dropTry.addedAt : keepTry.addedAt,
              ),
            ),
          );
        }
      }

      // Shopping list lines follow the kept product; quantities sum if the
      // same list already has the kept product.
      final DateTime mergeNow = _now();
      final List<ShoppingItemRow> dropItems =
          await (db.select(db.shoppingListItems)..where((t) => t.productRef.equals(dropRef))).get();
      for (final ShoppingItemRow row in dropItems) {
        final ShoppingItemRow? existing = await (db.select(db.shoppingListItems)
              ..where(
                (t) => t.listId.equals(row.listId) & t.productRef.equals(keepRef),
              ))
            .getSingleOrNull();
        if (existing == null) {
          // Also moves tombstones: the row must leave dropRef before the
          // dropped product row is deleted (FK restrict).
          await (db.update(db.shoppingListItems)..where((t) => t.id.equals(row.id))).write(
            ShoppingListItemsCompanion(
              productRef: Value<String>(keepRef),
              updatedAt: Value<DateTime>(mergeNow),
              version: Value<int>(row.version + 1),
            ),
          );
          continue;
        }
        final int nextVersion =
            (existing.version >= row.version ? existing.version : row.version) + 1;
        if (!existing.deleted && !row.deleted) {
          final int needed = existing.qtyNeeded + row.qtyNeeded;
          int taken = existing.takenQty + row.takenQty;
          if (taken > needed) {
            taken = needed;
          }
          await (db.update(db.shoppingListItems)..where((t) => t.id.equals(existing.id))).write(
            ShoppingListItemsCompanion(
              qtyNeeded: Value<int>(needed),
              takenQty: Value<int>(taken),
              updatedAt: Value<DateTime>(mergeNow),
              version: Value<int>(nextVersion),
            ),
          );
        } else if (existing.deleted && !row.deleted) {
          // The active line survives; its data replaces the kept tombstone.
          await (db.update(db.shoppingListItems)..where((t) => t.id.equals(existing.id))).write(
            ShoppingListItemsCompanion(
              qtyNeeded: Value<int>(row.qtyNeeded),
              unit: Value<String?>(row.unit ?? existing.unit),
              assigneeId: Value<String?>(row.assigneeId ?? existing.assigneeId),
              note: Value<String?>(row.note ?? existing.note),
              takenQty: Value<int>(row.takenQty),
              deleted: const Value<bool>(false),
              updatedAt: Value<DateTime>(mergeNow),
              version: Value<int>(nextVersion),
            ),
          );
        } else if (existing.deleted && row.deleted) {
          // Both lines were removed: keep one tombstone.
          await (db.update(db.shoppingListItems)..where((t) => t.id.equals(existing.id))).write(
            ShoppingListItemsCompanion(
              deleted: const Value<bool>(true),
              updatedAt: Value<DateTime>(mergeNow),
              version: Value<int>(nextVersion),
            ),
          );
        }
        // In the remaining cases the kept line stays as is; the dropped row
        // is always deleted below.
        await (db.delete(db.shoppingListItems)..where((t) => t.id.equals(row.id))).go();
      }

      // Origins follow the kept product (deleting the product row would
      // cascade-delete them); a group card must stay visible in its context.
      for (final ProductOriginRow origin in dropOrigins) {
        await db.into(db.productOrigins).insertOnConflictUpdate(
          ProductOriginsCompanion.insert(
            productRef: keepRef,
            space: origin.space,
            groupId: Value<String>(origin.groupId),
          ),
        );
      }
      // Carry the dropped product's photo onto the kept one when it has none;
      // otherwise the dropped photo file becomes an orphan after the delete.
      bool keepHasPhoto(Product p) =>
          (p.photoHash != null && p.photoHash!.isNotEmpty) ||
          (p.photoPath != null && p.photoPath!.isNotEmpty);
      bool dropHasPhoto(Product p) => keepHasPhoto(p);
      if (!keepHasPhoto(keep) && dropHasPhoto(drop)) {
        await (db.update(db.products)..where((t) => t.ref.equals(keepRef))).write(
          ProductsCompanion(
            photoPath: Value<String?>(drop.photoPath),
            photoHash: Value<String?>(drop.photoHash),
          ),
        );
      } else if (dropHasPhoto(drop)) {
        orphanPhotoPath = drop.photoPath;
      }

      await (db.delete(db.products)..where((t) => t.ref.equals(dropRef))).go();
      return (await productByRef(keepRef))!;
    });
    if (orphanPhotoPath != null) {
      await _removeOrphanPhoto(orphanPhotoPath);
    }
    return merged;
  }
}
