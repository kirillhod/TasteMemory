part of '../tastememory_repository.dart';

mixin _ExportOps on _RepositoryCore, _GroupOps, _ProductOps {
  // ---------------------------------------------------------------------------
  // Export bundles (pure read; never mutates)
  // ---------------------------------------------------------------------------

  Future<ExportBundle> buildGroupExportBundle({String? groupId}) async {
    final GroupManifest? manifest = await readManifest(groupId: groupId);
    if (manifest == null) {
      throw StateError('No group yet');
    }
    return _buildGroupBundle(manifest);
  }

  /// Bundle of MY author file for LAN sync / sync folders (invariant 1):
  /// contains the manifest and only MY group verdicts, plus the products and
  /// aliases those verdicts reference. Foreign verdicts and personal rows are
  /// never included.
  Future<ExportBundle> buildAuthorExportBundle({String? groupId}) async {
    final GroupManifest? manifest = await readManifest(groupId: groupId);
    if (manifest == null) {
      throw StateError('No group yet');
    }
    final AuthorProfile me = await _requireProfile();
    return _buildGroupBundle(manifest, authorId: me.id);
  }

  Future<ExportBundle> _buildGroupBundle(GroupManifest manifest, {String? authorId}) async {
    final Set<String> removedIds = manifest.members
        .where((GroupMember m) => m.removedAt != null)
        .map((GroupMember m) => m.id)
        .toSet();
    final List<VerdictRow> rows = await (db.select(db.verdicts)
          ..where((t) {
            Expression<bool> filter =
                t.space.equalsValue(Space.group) & t.groupId.equals(manifest.groupId);
            if (authorId != null) {
              filter = filter & t.authorId.equals(authorId);
            }
            return filter;
          }))
        .get();
    final List<Verdict> verdicts = rows
        .where((VerdictRow r) => !removedIds.contains(r.authorId))
        .map(_verdict)
        .toList();
    // Group shopping lists travel with every group bundle (full export and
    // author/LAN bundles alike): they are collaborative group data, not tied
    // to one author. Personal lists are never read here (ADR-040).
    final List<ShoppingList> shoppingLists = (await (db.select(db.shoppingLists)
              ..where(
                (t) =>
                    t.space.equalsValue(Space.group) &
                    t.groupId.equals(manifest.groupId),
              ))
            .get())
        .map(_shoppingList)
        .toList();
    List<ShoppingItem> shoppingItems = const <ShoppingItem>[];
    if (shoppingLists.isNotEmpty) {
      final List<String> listIds = shoppingLists.map((ShoppingList l) => l.id).toList();
      final List<ShoppingItem> items = <ShoppingItem>[];
      for (int i = 0; i < listIds.length; i += 400) {
        final List<String> chunk = listIds.sublist(
          i,
          i + 400 > listIds.length ? listIds.length : i + 400,
        );
        final List<ShoppingItemRow> rows = await (db.select(db.shoppingListItems)
              ..where((t) => t.listId.isIn(chunk)))
            .get();
        items.addAll(rows.map(_shoppingItem));
      }
      shoppingItems = items;
    }
    // Products created in this group travel even without any verdict yet, so
    // an editor's new product card reaches the owner on sync (ADR-072).
    final List<ProductOriginRow> groupOrigins = await (db.select(db.productOrigins)
          ..where(
            (t) =>
                t.space.equalsValue(Space.group) &
                t.groupId.equals(manifest.groupId),
          ))
        .get();
    // A product card with an explicit origin in this group is visible in the
    // group even without a group verdict (ADR-077), so its metadata rides
    // along. Foreign verdicts are never read here, so no personal/other-group
    // opinion can leak into the group JSON.
    final Set<String> refs = <String>{
      ...verdicts.map((Verdict v) => v.productRef),
      ...shoppingItems.map((ShoppingItem i) => i.productRef),
      ...groupOrigins.map((ProductOriginRow r) => r.productRef),
    };
    final (List<Product> products, List<CodeAlias> aliases) =
        await _collectProductsAndAliases(refs);
    // Invariant 2 (physical privacy): a group bundle is built ONLY from rows
    // with space == group. Personal verdicts/lists are never even read here.
    final ExportBundle bundle = ExportBundle(
      exportedAt: _now(),
      exportKind: ExportKind.group,
      manifest: manifest,
      authors: manifest.members
          .map((GroupMember m) => AuthorProfile(id: m.id, name: m.name, emoji: m.emoji, avatar: m.avatar))
          .toList(),
      products: products,
      aliases: aliases,
      verdicts: verdicts,
      shoppingLists: shoppingLists,
      shoppingItems: shoppingItems,
    );
    validateExportBundle(bundle);
    return bundle;
  }

  Future<(List<Product>, List<CodeAlias>)> _collectProductsAndAliases(
    Set<String> refs,
  ) async {
    final List<Product> products =
        (await db.select(db.products).get()).map(_product).where((Product p) => refs.contains(p.ref)).toList();
    final List<CodeAlias> aliases =
        (await db.select(db.productCodes).get()).map(_alias).where((CodeAlias a) => refs.contains(a.productRef)).toList();
    return (products, aliases);
  }

  Future<ExportBundle> buildPersonalBackupBundle() async {
    final AuthorProfile me = await _requireProfile();
    final List<VerdictRow> rows = await (db.select(db.verdicts)
          ..where((t) => t.space.equalsValue(Space.personal)))
        .get();
    final List<Verdict> verdicts = rows.map(_verdict).toList();
    final List<ProductOriginRow> personalOrigins = await (db.select(db.productOrigins)
          ..where((t) => t.space.equalsValue(Space.personal)))
        .get();
    // Personal-origin cards stay in Personal even when they also have verdicts
    // in a group (ADR-077); only personal verdicts are exported below.
    final (List<Product> products, List<CodeAlias> aliases) =
        await _collectProductsAndAliases(<String>{
          ...verdicts.map((Verdict v) => v.productRef),
          ...personalOrigins.map((ProductOriginRow r) => r.productRef),
        });
    final Set<String> verdictAuthors = verdicts.map((Verdict v) => v.authorId).toSet();
    final Map<String, AuthorProfile> authors = <String, AuthorProfile>{
      me.id: AuthorProfile(id: me.id, name: me.name, emoji: me.emoji, avatar: me.avatar),
      for (final String id in verdictAuthors) id: AuthorProfile(id: id, name: id, emoji: '🙂'),
    };
    final List<AuthorRow> known = await db.select(db.knownAuthors).get();
    for (final AuthorRow a in known) {
      if (authors.containsKey(a.id)) {
        authors[a.id] = AuthorProfile(id: a.id, name: a.name, emoji: a.emoji, avatar: a.avatar);
      }
    }
    final ExportBundle bundle = ExportBundle(
      exportedAt: _now(),
      exportKind: ExportKind.personalBackup,
      profile: AuthorProfile(id: me.id, name: me.name, emoji: me.emoji, avatar: me.avatar),
      authors: authors.values.toList(),
      products: products,
      aliases: aliases,
      verdicts: verdicts,
    );
    validateExportBundle(bundle);
    return bundle;
  }

  // ---------------------------------------------------------------------------
  // Import: preview (dry run) and atomic merge
  // ---------------------------------------------------------------------------

  Future<ImportPreview> previewImportSource(String source) async =>
      previewImportBundle(decodeExportBundle(source));

  String _bundleVerdictKey(Verdict v, String groupId) =>
      '${verdictKey(v.authorId, v.productRef, v.space)}|$groupId';

  Future<Map<String, Verdict>> _localVerdictsByBundleKey({
    Map<String, String> authorRemap = const <String, String>{},
  }) async {
    final Map<String, Verdict> result = <String, Verdict>{};
    for (final VerdictRow row in await db.select(db.verdicts).get()) {
      final Verdict stored = _verdict(row);
      final String mappedId = authorRemap[stored.authorId] ?? stored.authorId;
      final Verdict verdict =
          mappedId == stored.authorId ? stored : stored.copyWith(authorId: mappedId);
      final String key = _bundleVerdictKey(verdict, row.groupId);
      final Verdict? existing = result[key];
      result[key] = existing == null ? verdict : mergeVerdict(existing, verdict)!;
    }
    return result;
  }

  /// Resolves the local manifest that an incoming group [incomingManifest]
  /// merges into: a known local group with the same id wins, otherwise the
  /// active group (foreign file "gift"). Shared by preview and import so the
  /// dry run reports the same target as the real merge.
  Future<
    ({
      GroupManifest? base,
      GroupManifest merged,
      bool createsGroup,
      bool mergesForeignGroup,
      bool manifestChanged,
    })
  >
  _resolveImportManifest(GroupManifest incomingManifest, AuthorProfile? me) async {
    final GroupManifest? activeLocal = await readManifest();
    GroupManifest? sameLocal;
    for (final GroupManifest m in await readManifests()) {
      if (m.groupId == incomingManifest.groupId) {
        sameLocal = m;
        break;
      }
    }
    final GroupManifest? base = sameLocal ?? activeLocal;
    final GroupManifest merged = mergeManifest(
      base,
      incomingManifest,
      meId: me?.id,
      meName: me?.name,
      meEmoji: me?.emoji,
      meAvatar: me?.avatar,
    );
    return (
      base: base,
      merged: merged,
      createsGroup: base == null,
      mergesForeignGroup: base != null && base.groupId != incomingManifest.groupId,
      manifestChanged: base != null && jsonEncode(base.toJson()) != jsonEncode(merged.toJson()),
    );
  }

  ({String productRef, CodeKind kind, DateTime createdAt}) _resolveAliasConflict(
    CodeRow existing,
    CodeAlias incoming,
  ) {
    final String ref = existing.productRef.compareTo(incoming.productRef) <= 0
        ? existing.productRef
        : incoming.productRef;
    final CodeKind kind = existing.kind == CodeKind.weight || incoming.kind == CodeKind.weight
        ? CodeKind.weight
        : CodeKind.extra;
    // Compare moments, not DateTime objects: drift reads local DateTimes while
    // bundle JSON parses as UTC, so `==` would see a phantom change on import.
    final DateTime createdAt = incoming.createdAt.isBefore(existing.createdAt)
        ? incoming.createdAt
        : existing.createdAt;
    return (productRef: ref, kind: kind, createdAt: createdAt);
  }

  bool _aliasDiffers(
    CodeRow existing,
    ({String productRef, CodeKind kind, DateTime createdAt}) resolved,
  ) {
    return resolved.productRef != existing.productRef ||
        resolved.kind != existing.kind ||
        !resolved.createdAt.isAtSameMomentAs(existing.createdAt);
  }

  /// Candidate device-local path for each photo hash already present in the
  /// local catalog, built once per preview/import (avoids O(products²) scans
  /// when importing thousands of products with photos).
  Map<String, String?> _existingPhotoPaths(Iterable<Product> products) {
    final Map<String, String?> paths = <String, String?>{};
    for (final Product product in products) {
      final String? hash = product.photoHash;
      final String? path = product.photoPath;
      if (hash == null || hash.isEmpty || path == null || path.isEmpty) {
        continue;
      }
      paths.putIfAbsent(hash, () => path);
    }
    return paths;
  }

  /// Local file path for a bundle product's [photoHash] on THIS device.
  ///
  /// Incoming `photo_path` values are another phone's path and are never
  /// trusted. The photo is resolved from (1) an existing local product file
  /// with the same hash, (2) supplied transfer bytes, or (3) the already stored
  /// content-addressed file under `docs/photos/`. Returns null when the bytes
  /// are not available locally yet (ADR-052).
  String? _resolveLocalPhotoPath(
    String? hash, {
    required Map<String, String?> existingPhotoPaths,
    required Map<String, Uint8List> photos,
    required Map<String, String?> cache,
  }) {
    if (hash == null || hash.isEmpty) {
      return null;
    }
    if (cache.containsKey(hash)) {
      return cache[hash];
    }
    String? path;
    if (isPhotoHashHex(hash)) {
      final String? candidate = existingPhotoPaths[hash];
      if (candidate != null && candidate.isNotEmpty) {
        try {
          final File file = File(candidate);
          if (file.existsSync() && photoHashHex(file.readAsBytesSync()) == hash) {
            path = candidate;
          }
        } on Object {
          // Fall back to transfer bytes / stored file below.
        }
      }
      if (path == null) {
        final Uint8List? bytes = photos[hash];
        if (bytes != null) {
          path = _storePhotoBytes(hash, bytes);
        }
      }
      path ??= _storedPhotoPathSync(hash);
    }
    cache[hash] = path;
    return path;
  }

  /// Drops a foreign device-local `photo_path` and binds the content hash to
  /// its local file path on this device (if available).
  Product _normalizeImportedProduct(
    Product incoming, {
    required Map<String, String?> existingPhotoPaths,
    required Map<String, Uint8List> photos,
    required Map<String, String?> cache,
  }) {
    final String? rawHash = incoming.photoHash;
    final String? hash = (rawHash == null || rawHash.isEmpty) ? null : rawHash;
    final String? localPath = hash == null
        ? null
        : _resolveLocalPhotoPath(
            hash,
            existingPhotoPaths: existingPhotoPaths,
            photos: photos,
            cache: cache,
          );
    return incoming.copyWith(photoPath: localPath, photoHash: hash);
  }

  /// After a merge the winning `photoHash` decides the photo; its local path
  /// must be re-resolved on this device (the winner may be the local copy, or
  /// the local file may be stale from an older sync).
  Product _bindMergedPhotoPath(
    Product merged, {
    required Map<String, String?> existingPhotoPaths,
    required Map<String, Uint8List> photos,
    required Map<String, String?> cache,
  }) {
    final String? hash = merged.photoHash;
    if (hash == null || hash.isEmpty) {
      return merged;
    }
    final String? localPath = _resolveLocalPhotoPath(
      hash,
      existingPhotoPaths: existingPhotoPaths,
      photos: photos,
      cache: cache,
    );
    return merged.photoPath == localPath ? merged : merged.copyWith(photoPath: localPath);
  }

  bool _bundleCarriesPhotoHashes(ExportBundle bundle) =>
      bundle.products.any((Product p) => p.photoHash != null && p.photoHash!.isNotEmpty);

  Future<ImportPreview> previewImportBundle(ExportBundle bundle) async {
    if (bundle.exportKind == ExportKind.personalBackup) {
      await _ensurePersonalBackupIdentityAllowed(bundle);
    }
    if (_bundleCarriesPhotoHashes(bundle)) {
      await _ensureDocsDir();
    }
    final AuthorProfile? me = await myProfile();
    final AuthorProfile? backupOwner =
        bundle.exportKind == ExportKind.personalBackup ? personalBackupOwner(bundle) : null;
    final AuthorProfile? backupTarget =
        bundle.exportKind == ExportKind.personalBackup ? (backupOwner ?? me) : null;
    final ExportBundle effective =
        backupTarget == null ? bundle : _remapPersonalBundle(bundle, backupTarget);
    final Map<String, String?> photoPathCache = <String, String?>{};
    final List<Product> localProducts = (await db.select(db.products).get()).map(_product).toList();
    final Map<String, Product> productsByRef = <String, Product>{
      for (final Product p in localProducts) p.ref: p,
    };
    final Map<String, String?> existingPhotoPaths = _existingPhotoPaths(localProducts);
    final ({
      GroupManifest? base,
      GroupManifest merged,
      bool createsGroup,
      bool mergesForeignGroup,
      bool manifestChanged,
    })?
    resolvedManifest = effective.manifest == null
        ? null
        : await _resolveImportManifest(effective.manifest!, me);
    final bool hasManifest = effective.manifest != null;
    final bool createsGroup = resolvedManifest?.createsGroup ?? false;
    final bool mergesForeignGroup = resolvedManifest?.mergesForeignGroup ?? false;
    final String targetGroupId = resolvedManifest?.merged.groupId ?? '';
    final Set<String> removedMemberIds = <String>{
      if (resolvedManifest != null)
        for (final GroupMember m in resolvedManifest.merged.members)
          if (m.removedAt != null) m.id,
    };
    final Map<String, String> authorRemap =
        bundle.exportKind == ExportKind.personalBackup &&
            backupOwner != null &&
            me != null &&
            backupOwner.id != me.id
        ? <String, String>{me.id: backupOwner.id}
        : const <String, String>{};
    final Map<String, Verdict> verdictsByKey =
        await _localVerdictsByBundleKey(authorRemap: authorRemap);
    final Map<String, CodeRow> localAliases = <String, CodeRow>{
      for (final CodeRow a in await db.select(db.productCodes).get()) a.code: a,
    };
    final Set<String> localAuthors = (await db.select(db.knownAuthors).get()).map((AuthorRow a) => a.id).toSet();

    int newProducts = 0, updatedProducts = 0;
    for (final Product incomingRaw in effective.products) {
      final Product incoming = _normalizeImportedProduct(
        incomingRaw,
        existingPhotoPaths: existingPhotoPaths,
        photos: const <String, Uint8List>{},
        cache: photoPathCache,
      );
      final Product? existing = productsByRef[incoming.ref];
      if (existing == null) {
        newProducts++;
      } else {
        final Product merged = _bindMergedPhotoPath(
          mergeProduct(existing, incoming),
          existingPhotoPaths: existingPhotoPaths,
          photos: const <String, Uint8List>{},
          cache: photoPathCache,
        );
        if (merged != existing) {
          updatedProducts++;
        }
      }
    }

    int newVerdicts = 0, updatedVerdicts = 0, unchanged = 0;
    for (final Verdict incoming in effective.verdicts) {
      if (incoming.space == Space.group && removedMemberIds.contains(incoming.authorId)) {
        continue;
      }
      final String gid = incoming.space == Space.personal ? '' : targetGroupId;
      final Verdict? existing = verdictsByKey[_bundleVerdictKey(incoming, gid)];
      if (existing == null) {
        newVerdicts++;
      } else if (mergeVerdict(existing, incoming) != existing) {
        updatedVerdicts++;
      } else {
        unchanged++;
      }
    }

    int newAuthors = 0;
    for (final AuthorProfile a in effective.authors) {
      if (removedMemberIds.contains(a.id)) {
        continue;
      }
      // Import saves the owning profile before merging the bundle's authors,
      // so the target profile itself never counts as a newly added author.
      if (bundle.exportKind == ExportKind.personalBackup &&
          backupTarget != null &&
          a.id == backupTarget.id) {
        continue;
      }
      if (!localAuthors.contains(a.id)) {
        newAuthors++;
      }
    }

    int changedAliases = 0;
    for (final CodeAlias a in effective.aliases) {
      final CodeRow? existing = localAliases[a.code];
      if (existing == null) {
        changedAliases++;
        continue;
      }
      final resolved = _resolveAliasConflict(existing, a);
      if (_aliasDiffers(existing, resolved)) {
        changedAliases++;
      }
    }

    int newShoppingLists = 0, updatedShoppingLists = 0;
    int newShoppingItems = 0, updatedShoppingItems = 0;
    if (hasManifest && targetGroupId.isNotEmpty) {
      final Map<String, ShoppingList> localLists = <String, ShoppingList>{
        for (final ShoppingListRow r in await db.select(db.shoppingLists).get())
          r.id: _shoppingList(r),
      };
      for (final ShoppingList incomingRaw in effective.shoppingLists) {
        final ShoppingList incoming =
            incomingRaw.copyWith(space: Space.group, groupId: targetGroupId);
        final ShoppingList? existing = localLists[incoming.id];
        final ShoppingList merged = mergeShoppingList(existing, incoming)!;
        final ShoppingList normalized =
            merged.copyWith(space: Space.group, groupId: targetGroupId);
        if (existing == null) {
          newShoppingLists++;
          localLists[incoming.id] = normalized;
        } else if (normalized != existing) {
          updatedShoppingLists++;
          localLists[incoming.id] = normalized;
        }
      }
      final Map<String, ShoppingItem> localItems = <String, ShoppingItem>{
        for (final ShoppingItemRow r in await db.select(db.shoppingListItems).get())
          shoppingItemKey(r.listId, r.productRef): _shoppingItem(r),
      };
      for (final ShoppingItem incoming in effective.shoppingItems) {
        final String key = shoppingItemKey(incoming.listId, incoming.productRef);
        final ShoppingItem? existing = localItems[key];
        final ShoppingItem merged = mergeShoppingItem(existing, incoming)!;
        if (existing == null) {
          newShoppingItems++;
          localItems[key] = merged;
        } else if (canonicalJson(merged.toJson()) != canonicalJson(existing.toJson())) {
          updatedShoppingItems++;
          localItems[key] = merged;
        }
      }
    }

    return ImportPreview(
      bundle: effective,
      newProducts: newProducts,
      updatedProducts: updatedProducts,
      newVerdicts: newVerdicts,
      updatedVerdicts: updatedVerdicts,
      unchangedVerdicts: unchanged,
      newAuthors: newAuthors,
      changedAliases: changedAliases,
      createsGroup: createsGroup,
      mergesForeignGroup: mergesForeignGroup,
      newShoppingLists: newShoppingLists,
      updatedShoppingLists: updatedShoppingLists,
      newShoppingItems: newShoppingItems,
      updatedShoppingItems: updatedShoppingItems,
    );
  }

  Future<ImportResult> importFromSource(String source) async =>
      importBundle(decodeExportBundle(source));

  /// Personal backup identity guard (ADR-048): switching to the saved author
  /// id is allowed only while this device has no groups; otherwise the user
  /// must leave/remove groups first. Returns normally when allowed.
  Future<void> _ensurePersonalBackupIdentityAllowed(ExportBundle bundle) async {
    final AuthorProfile? owner = personalBackupOwner(bundle);
    final String? currentId = await getSetting(SettingKeys.profileId);
    if (owner == null || currentId == null || owner.id == currentId) {
      return;
    }
    final List<GroupManifest> manifests = await readManifests();
    if (manifests.isNotEmpty) {
      throw const ImportFormatException(
        ImportProblem.invalidData,
        issue: ImportIssue.personalBackupIdentityWithGroups,
      );
    }
  }

  /// Restores onboarding directly from a personal backup (ADR-048): the saved
  /// owner profile becomes the current profile, then the backup data is
  /// imported atomically. Nothing is created when the file is rejected.
  Future<ImportResult> completeOnboardingWithPersonalBackup(
    ExportBundle bundle, {
    Map<String, Uint8List> photos = const <String, Uint8List>{},
  }) async {
    validateExportBundle(bundle);
    if (bundle.exportKind != ExportKind.personalBackup) {
      throw ArgumentError.value(
        bundle.exportKind,
        'bundle',
        'Personal backup expected for onboarding import',
      );
    }
    if (photos.isNotEmpty || _bundleCarriesPhotoHashes(bundle)) {
      await _ensureDocsDir();
    }
    return db.transaction(() async {
      final DateTime now = _now();
      final AuthorProfile saved = personalBackupOwner(bundle) ??
          AuthorProfile(id: await _newAuthorId(), name: 'Я', emoji: '🙂');
      await _saveOwnProfile(saved, now: now);
      await _writeOnboardingDefaults(now: now, withFamily: false);
      final ExportBundle effective = _remapPersonalBundle(bundle, saved);
      final ImportResult result =
          await _importBundleInTx(effective, photos: photos, now: now);
      await _raiseVersionFloorFor(saved.id);
      return result;
    });
  }

  /// Applies the whole bundle in ONE transaction. Any failure rolls everything
  /// back — there is no partial import (invariant 5, test 16).
  Future<ImportResult> importBundle(
    ExportBundle bundle, {
    Map<String, Uint8List> photos = const <String, Uint8List>{},
  }) async {
    // Re-validate even if the caller already decoded the bundle.
    validateExportBundle(bundle);
    if (photos.isNotEmpty || _bundleCarriesPhotoHashes(bundle)) {
      await _ensureDocsDir();
    }

    return db.transaction(() async {
      final DateTime now = _now();
      AuthorProfile me = await _requireProfile();
      ExportBundle effective = bundle;
      if (bundle.exportKind == ExportKind.personalBackup) {
        await _ensurePersonalBackupIdentityAllowed(bundle);
        final AuthorProfile? owner = personalBackupOwner(bundle);
        if (owner != null) {
          if (owner.id != me.id) {
            await _remapLocalAuthor(me.id, owner.id, now);
          }
          await _saveOwnProfile(owner, now: now);
          me = owner;
        }
        effective = _remapPersonalBundle(bundle, me);
      }
      final ImportResult result =
          await _importBundleInTx(effective, photos: photos, now: now);
      if (bundle.exportKind == ExportKind.personalBackup) {
        await _raiseVersionFloorFor(me.id);
      }
      return result;
    });
  }

  Future<void> _remapLocalAuthor(String oldId, String newId, DateTime now) async {
    if (oldId == newId) {
      return;
    }
    final List<VerdictRow> rows = await (db.select(db.verdicts)
          ..where((t) => t.authorId.equals(oldId)))
        .get();
    for (final VerdictRow row in rows) {
      final Verdict incoming = _verdict(row).copyWith(authorId: newId);
      final VerdictRow? existingRow =
          await _verdictRow(newId, row.productRef, row.space, row.groupId);
      final Verdict winner = existingRow == null
          ? incoming
          : mergeVerdict(_verdict(existingRow), incoming)!;
      await db.into(db.verdicts).insertOnConflictUpdate(
        _verdictCompanion(winner, groupId: row.groupId),
      );
      await (db.delete(db.verdicts)..where(
            (t) =>
                t.authorId.equals(oldId) &
                t.productRef.equals(row.productRef) &
                t.space.equalsValue(row.space) &
                t.groupId.equals(row.groupId),
          ))
          .go();
    }
    await (db.delete(db.knownAuthors)..where((t) => t.id.equals(oldId))).go();
  }

  Future<void> _saveOwnProfile(AuthorProfile profile, {required DateTime now}) async {
    final String cleanName = profile.name.trim().isEmpty ? 'Я' : profile.name.trim();
    final String emoji = profile.emoji.isEmpty ? '🙂' : profile.emoji;
    await db.into(db.knownAuthors).insertOnConflictUpdate(
      KnownAuthorsCompanion.insert(
        id: profile.id,
        name: cleanName,
        emoji: Value<String>(emoji),
        avatar: Value<String?>(profile.avatar),
        updatedAt: now,
      ),
    );
    await setSetting(SettingKeys.profileId, profile.id);
    final List<GroupManifest> manifests = _manifestsFromSettings(await _settingsMap());
    for (final GroupManifest m in manifests) {
      if (m.memberById(profile.id) == null) {
        continue;
      }
      final List<GroupMember> members = m.members
          .map(
            (GroupMember x) => x.id == profile.id
                ? x.copyWith(name: cleanName, emoji: emoji, avatar: profile.avatar)
                : x,
          )
          .toList();
      await _saveManifest(m.copyWith(members: members));
    }
  }

  /// Rewrites a personal backup bundle so every author/verdict belongs to the
  /// current profile (ADR-048). Old backups with a single foreign author keep
  /// that author's profile via [personalBackupOwner].
  ExportBundle _remapPersonalBundle(ExportBundle bundle, AuthorProfile me) {
    final Map<String, Verdict> verdictsByKey = <String, Verdict>{};
    for (final Verdict verdict in bundle.verdicts) {
      final Verdict remapped = verdict.copyWith(authorId: me.id);
      final String key = verdictKey(me.id, remapped.productRef, remapped.space);
      verdictsByKey[key] = mergeVerdict(verdictsByKey[key], remapped)!;
    }
    return bundle.copyWith(
      profile: AuthorProfile(id: me.id, name: me.name, emoji: me.emoji, avatar: me.avatar),
      authors: <AuthorProfile>[
        AuthorProfile(id: me.id, name: me.name, emoji: me.emoji, avatar: me.avatar),
      ],
      verdicts: verdictsByKey.values.toList(),
    );
  }

  Future<void> _raiseVersionFloorFor(String authorId) async {
    final List<VerdictRow> rows = await (db.select(db.verdicts)
          ..where((t) => t.authorId.equals(authorId)))
        .get();
    int maxVersion = 0;
    for (final VerdictRow row in rows) {
      if (row.version > maxVersion) {
        maxVersion = row.version;
      }
    }
    final String? raw = await getSetting(SettingKeys.verdictVersionFloor);
    final int current = int.tryParse(raw ?? '') ?? 0;
    final int next = maxVersion + 1;
    if (next > current) {
      await setSetting(SettingKeys.verdictVersionFloor, next.toString());
    }
  }

  Future<ImportResult> _importBundleInTx(
    ExportBundle bundle, {
    required Map<String, Uint8List> photos,
    required DateTime now,
  }) async {
      final AuthorProfile me = await _requireProfile();

      // --- Products (photos resolved locally by content hash, ADR-052) ------
      final Map<String, Product> existingProducts = <String, Product>{
        for (final ProductRow r in await db.select(db.products).get()) r.ref: _product(r),
      };
      final Map<String, String?> existingPhotoPaths =
          _existingPhotoPaths(existingProducts.values);
      final Map<String, String?> photoPathCache = <String, String?>{};
      int productsAdded = 0, productsUpdated = 0;
      final List<ProductsCompanion> productInserts = <ProductsCompanion>[];
      final List<ProductsCompanion> productUpdates = <ProductsCompanion>[];
      for (final Product incomingRaw in bundle.products) {
        final Product incoming = _normalizeImportedProduct(
          incomingRaw,
          existingPhotoPaths: existingPhotoPaths,
          photos: photos,
          cache: photoPathCache,
        );
        final Product? existing = existingProducts[incoming.ref];
        if (existing == null) {
          productInserts.add(_productCompanion(incoming));
          existingProducts[incoming.ref] = incoming;
          productsAdded++;
        } else {
          Product merged = mergeProduct(existing, incoming);
          merged = _bindMergedPhotoPath(
            merged,
            existingPhotoPaths: existingPhotoPaths,
            photos: photos,
            cache: photoPathCache,
          );
          if (merged != existing) {
            productUpdates.add(_productCompanion(merged));
            existingProducts[incoming.ref] = merged;
            productsUpdated++;
          }
        }
      }
      if (productInserts.isNotEmpty || productUpdates.isNotEmpty) {
        await db.batch((Batch batch) {
          if (productInserts.isNotEmpty) {
            batch.insertAll(db.products, productInserts);
          }
          if (productUpdates.isNotEmpty) {
            batch.insertAllOnConflictUpdate(db.products, productUpdates);
          }
        });
      }

      // --- Aliases ----------------------------------------------------------
      final Map<String, CodeRow> existingAliases = <String, CodeRow>{
        for (final CodeRow r in await db.select(db.productCodes).get()) r.code: r,
      };
      int aliasesChanged = 0;
      for (final CodeAlias incoming in bundle.aliases) {
        final CodeRow? existing = existingAliases[incoming.code];
        if (existing == null) {
          await _upsertAlias(incoming);
          existingAliases[incoming.code] = CodeRow(
            code: incoming.code,
            productRef: incoming.productRef,
            kind: incoming.kind,
            createdAt: incoming.createdAt,
            schemaVersion: incoming.schemaVersion,
          );
          aliasesChanged++;
        } else {
          // Commutative conflict resolution: smaller product ref wins; weighted
          // kind wins over extra; the earlier creation date is kept.
          final resolved = _resolveAliasConflict(existing, incoming);
          if (_aliasDiffers(existing, resolved)) {
            await _upsertAlias(
              CodeAlias(
                code: incoming.code,
                productRef: resolved.productRef,
                kind: resolved.kind,
                createdAt: resolved.createdAt,
              ),
            );
            aliasesChanged++;
          }
        }
      }

      // --- Target manifest (same group or "gift" merged into the active group)
      final GroupManifest? incomingManifest = bundle.manifest;
      final ({
        GroupManifest? base,
        GroupManifest merged,
        bool createsGroup,
        bool mergesForeignGroup,
        bool manifestChanged,
      })?
      resolvedManifest = incomingManifest == null
          ? null
          : await _resolveImportManifest(incomingManifest, me);
      final String targetGroupId = resolvedManifest?.merged.groupId ?? '';
      final Set<String> removedMemberIds = <String>{
        if (resolvedManifest != null)
          for (final GroupMember m in resolvedManifest.merged.members)
            if (m.removedAt != null) m.id,
      };

      // --- Authors ----------------------------------------------------------
      final Map<String, AuthorRow> existingAuthors = <String, AuthorRow>{
        for (final AuthorRow r in await db.select(db.knownAuthors).get()) r.id: r,
      };
      final Set<String> bundleAuthorIds = bundle.authors.map((AuthorProfile a) => a.id).toSet();
      // Freshness only reflects authors whose data actually arrived in this
      // bundle (their verdicts), not every name listed in the manifest.
      final Set<String> freshAuthorIds = <String>{
        if (incomingManifest != null)
          for (final Verdict v in bundle.verdicts)
            if (v.authorId != me.id && !removedMemberIds.contains(v.authorId)) v.authorId,
      };
      int authorsAdded = 0;
      for (final AuthorProfile incoming in bundle.authors) {
        if (removedMemberIds.contains(incoming.id)) {
          continue;
        }
        final AuthorRow? existing = existingAuthors[incoming.id];
        if (existing == null) {
          await db.into(db.knownAuthors).insert(
            KnownAuthorsCompanion.insert(
              id: incoming.id,
              name: incoming.name,
              emoji: Value<String>(incoming.emoji),
              avatar: Value<String?>(incoming.avatar),
              updatedAt: now,
            ),
          );
          authorsAdded++;
        } else if (incoming.id != me.id) {
          // My own profile is never overwritten by an import. For other authors
          // the incoming name/emoji is the latest knowledge we have.
          await (db.update(db.knownAuthors)..where((t) => t.id.equals(incoming.id))).write(
            KnownAuthorsCompanion(
              name: incoming.name.trim().isEmpty ? const Value<String>.absent() : Value<String>(incoming.name),
              emoji: incoming.emoji.isEmpty ? const Value<String>.absent() : Value<String>(incoming.emoji),
              avatar: incoming.avatar == null ? const Value<String?>.absent() : Value<String?>(incoming.avatar),
              updatedAt: Value<DateTime>(now),
            ),
          );
        }
      }
      // --- Manifest (same group or "gift" merged into the active group) ------
      bool groupCreated = false, groupMerged = false;
      if (incomingManifest != null) {
        final ({
          GroupManifest? base,
          GroupManifest merged,
          bool createsGroup,
          bool mergesForeignGroup,
          bool manifestChanged,
        }) resolved = resolvedManifest!;
        final GroupManifest? base = resolved.base;
        final GroupManifest merged = resolved.merged;
        groupCreated = resolved.createsGroup;
        groupMerged = resolved.manifestChanged;
        if (base == null || groupMerged) {
          await _saveManifest(merged);
        }
        if (base == null) {
          await setActiveGroup(merged.groupId);
          await setActiveSpace(Space.group);
        }
        // Every manifest member gets a known-author profile so the UI can show
        // names/emojis of imported family members.
        for (final GroupMember member in merged.members) {
          if (member.removedAt != null) {
            continue;
          }
          if (!existingAuthors.containsKey(member.id) && member.id != me.id) {
            await db.into(db.knownAuthors).insertOnConflictUpdate(
              KnownAuthorsCompanion.insert(
                id: member.id,
                name: member.name,
                emoji: Value<String>(member.emoji),
                avatar: Value<String?>(member.avatar),
                updatedAt: now,
              ),
            );
            existingAuthors[member.id] = AuthorRow(
              id: member.id,
              name: member.name,
              emoji: member.emoji,
              avatar: member.avatar,
              updatedAt: now,
            );
            if (!bundleAuthorIds.contains(member.id)) {
              authorsAdded++;
            }
          }
        }
      }

      // Every product card carried by the bundle belongs to the bundle's
      // context (creation or explicit share, ADR-072/ADR-077); record that
      // origin even when the local device already knew the product from
      // another context, so an unrated shared card arrives in this group.
      for (final Product product in bundle.products) {
        await _ensureProductOrigin(
          product.ref,
          space: incomingManifest != null && targetGroupId.isNotEmpty
              ? Space.group
              : Space.personal,
          groupId: incomingManifest != null ? targetGroupId : '',
        );
      }

      // Per-group freshness (ADR-034): incoming data only refreshes timestamps
      // of the group it was merged into (the active group for foreign files).
      if (incomingManifest != null && targetGroupId.isNotEmpty) {
        for (final String authorId in freshAuthorIds) {
          await db.into(db.groupFreshness).insertOnConflictUpdate(
            GroupFreshnessCompanion.insert(
              groupId: targetGroupId,
              authorId: authorId,
              lastReceivedAt: now,
            ),
          );
        }
      }

      // --- Removed members: delete their group verdicts everywhere -----------
      if (removedMemberIds.isNotEmpty && targetGroupId.isNotEmpty) {
        await (db.delete(db.verdicts)..where(
              (t) =>
                  t.space.equalsValue(Space.group) &
                  t.groupId.equals(targetGroupId) &
                  t.authorId.isIn(removedMemberIds),
            ))
            .go();
        await (db.delete(db.groupFreshness)
              ..where(
                (t) =>
                    t.groupId.equals(targetGroupId) & t.authorId.isIn(removedMemberIds),
              ))
            .go();
        final List<ShoppingListRow> groupLists = await (db.select(db.shoppingLists)
              ..where(
                (t) =>
                    t.space.equalsValue(Space.group) &
                    t.groupId.equals(targetGroupId),
              ))
              .get();
        final Set<String> listIds = groupLists.map((ShoppingListRow r) => r.id).toSet();
        if (listIds.isNotEmpty) {
          await (db.update(db.shoppingListItems)
                ..where(
                  (t) => t.listId.isIn(listIds) & t.assigneeId.isIn(removedMemberIds),
                ))
              .write(const ShoppingListItemsCompanion(assigneeId: Value<String?>(null)));
        }
      }

      // --- Verdicts ---------------------------------------------------------
      final Map<String, Verdict> existingVerdicts = await _localVerdictsByBundleKey();
      int verdictsAdded = 0, verdictsUpdated = 0;
      final List<VerdictsCompanion> verdictInserts = <VerdictsCompanion>[];
      final List<VerdictsCompanion> verdictUpdates = <VerdictsCompanion>[];
      for (final Verdict incoming in bundle.verdicts) {
        if (incoming.space == Space.group && removedMemberIds.contains(incoming.authorId)) {
          continue;
        }
        final String gid = incoming.space == Space.personal ? '' : targetGroupId;
        final String key = _bundleVerdictKey(incoming, gid);
        final Verdict? existing = existingVerdicts[key];
        final Verdict winner = mergeVerdict(existing, incoming)!;
        if (existing == null) {
          verdictInserts.add(_verdictCompanion(winner, groupId: gid));
          verdictsAdded++;
        } else if (winner != existing) {
          verdictUpdates.add(_verdictCompanion(winner, groupId: gid));
          verdictsUpdated++;
        }
        existingVerdicts[key] = winner;
      }
      if (verdictInserts.isNotEmpty || verdictUpdates.isNotEmpty) {
        await db.batch((Batch batch) {
          if (verdictInserts.isNotEmpty) {
            batch.insertAll(db.verdicts, verdictInserts);
          }
          if (verdictUpdates.isNotEmpty) {
            batch.insertAllOnConflictUpdate(db.verdicts, verdictUpdates);
          }
        });
      }

      // --- Group shopping lists (ADR-040) ------------------------------------
      // Personal lists are never in bundles (validated); group lists of a
      // foreign/gift bundle are re-homed to the target group like verdicts.
      // Local `takenQty` progress is preserved and clamped to the new quantity.
      int shoppingListsChanged = 0, shoppingItemsChanged = 0;
      if (incomingManifest != null && targetGroupId.isNotEmpty) {
        final Map<String, ShoppingList> localLists = <String, ShoppingList>{
          for (final ShoppingListRow r in await db.select(db.shoppingLists).get())
            r.id: _shoppingList(r),
        };
        for (final ShoppingList incomingRaw in bundle.shoppingLists) {
          final ShoppingList incoming =
              incomingRaw.copyWith(space: Space.group, groupId: targetGroupId);
          final ShoppingList? existing = localLists[incoming.id];
          final ShoppingList winner = mergeShoppingList(existing, incoming)!;
          final ShoppingList normalized =
              winner.copyWith(space: Space.group, groupId: targetGroupId);
          if (existing == null) {
            await db.into(db.shoppingLists).insert(_shoppingListCompanion(normalized));
            localLists[normalized.id] = normalized;
            shoppingListsChanged++;
          } else if (normalized != existing) {
            await db
                .into(db.shoppingLists)
                .insertOnConflictUpdate(_shoppingListCompanion(normalized));
            localLists[normalized.id] = normalized;
            shoppingListsChanged++;
          }
        }

        final Map<String, ShoppingItem> localItemsByKey = <String, ShoppingItem>{};
        final Map<String, ShoppingItem> localItemsById = <String, ShoppingItem>{};
        for (final ShoppingItemRow r in await db.select(db.shoppingListItems).get()) {
          final ShoppingItem item = _shoppingItem(r);
          localItemsByKey[shoppingItemKey(item.listId, item.productRef)] = item;
          localItemsById[item.id] = item;
        }
        for (final ShoppingItem incoming in bundle.shoppingItems) {
          final String key = shoppingItemKey(incoming.listId, incoming.productRef);
          final ShoppingItem? existing = localItemsByKey[key];
          final ShoppingItem winner = mergeShoppingItem(existing, incoming)!;
          int nextTaken = 0;
          if (existing != null && !winner.deleted) {
            nextTaken = existing.takenQty > winner.qtyNeeded ? winner.qtyNeeded : existing.takenQty;
          }
          final String? nextAssignee =
              winner.assigneeId != null && removedMemberIds.contains(winner.assigneeId)
                  ? null
                  : winner.assigneeId;
          final ShoppingItem toStore = winner.copyWith(
            takenQty: winner.deleted ? 0 : nextTaken,
            assigneeId: nextAssignee,
          );
          final bool same = existing != null &&
              existing.id == toStore.id &&
              canonicalJson(existing.toJson()) == canonicalJson(toStore.toJson());
          if (same) {
            continue;
          }
          shoppingItemsChanged++;
          if (existing != null && existing.id != toStore.id) {
            // The winning record carries another device's line id; replace the
            // local row so both devices converge to the same line id.
            await (db.delete(db.shoppingListItems)..where((t) => t.id.equals(existing.id))).go();
            localItemsById.remove(existing.id);
          }
          final ShoppingItem? idClash = localItemsById[toStore.id];
          if (idClash != null &&
              shoppingItemKey(idClash.listId, idClash.productRef) != key) {
            await (db.delete(db.shoppingListItems)..where((t) => t.id.equals(toStore.id))).go();
            localItemsByKey.remove(shoppingItemKey(idClash.listId, idClash.productRef));
            localItemsById.remove(toStore.id);
          }
          await db.into(db.shoppingListItems).insertOnConflictUpdate(_shoppingItemCompanion(toStore));
          localItemsByKey[key] = toStore;
          localItemsById[toStore.id] = toStore;
        }
      }

      await setSetting(SettingKeys.lastImportAt, now.toIso8601String());

      return ImportResult(
        productsAdded: productsAdded,
        productsUpdated: productsUpdated,
        verdictsAdded: verdictsAdded,
        verdictsUpdated: verdictsUpdated,
        authorsAdded: authorsAdded,
        aliasesChanged: aliasesChanged,
        groupCreated: groupCreated,
        groupMerged: groupMerged,
        shoppingListsChanged: shoppingListsChanged,
        shoppingItemsChanged: shoppingItemsChanged,
      );
  }

  /// Shares one product card into another context (ADR-031, ADR-077).
  ///
  /// Target is Personal or another writable group. If I have an active verdict
  /// in the source context, a copy of MY verdict is written to the target
  /// (foreign authors' verdicts are never copied). If the card has no active
  /// verdict of mine there, the target context gets an explicit product origin,
  /// so the unrated card is visible there as well. Returns the copied verdict
  /// or null for a card-only share.
  Future<Verdict?> shareProduct({
    required String productRef,
    required Space targetSpace,
    String? targetGroupId,
    required Space sourceSpace,
    String? sourceGroupId,
  }) async {
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final Product? product = await productByRef(productRef);
      if (product == null) {
        throw ArgumentError.value(productRef, 'productRef', 'unknown product');
      }
      final String sourceGid = sourceSpace == Space.personal
          ? ''
          : (sourceGroupId ?? (await readManifest())?.groupId ?? '');
      final String targetGid;
      if (targetSpace == Space.personal) {
        targetGid = '';
      } else {
        final GroupManifest? target = await readManifest(groupId: targetGroupId);
        if (target == null) {
          throw ArgumentError.value(targetGroupId, 'targetGroupId', 'unknown group');
        }
        targetGid = target.groupId;
        await _ensureCanWriteGroup(targetGid);
      }
      if (sourceSpace == targetSpace && sourceGid == targetGid) {
        throw ArgumentError('Source and target contexts are the same');
      }
      final VerdictRow? source = await _verdictRow(me.id, productRef, sourceSpace, sourceGid);
      if (source == null || source.deleted) {
        await _ensureProductOrigin(
          productRef,
          space: targetSpace,
          groupId: targetGid,
        );
        return null;
      }
      final VerdictRow? prev = await _verdictRow(me.id, productRef, targetSpace, targetGid);
      final DateTime now = _now();
      final Verdict next = Verdict(
        authorId: me.id,
        productRef: productRef,
        space: targetSpace,
        value: source.value,
        stars: source.stars,
        note: source.note,
        updatedAt: now,
        version: await _nextVersion(prev?.version),
        deleted: false,
      );
      await db.into(db.verdicts).insertOnConflictUpdate(
        _verdictCompanion(next, groupId: targetGid),
      );
      return next;
    });
  }

  /// Removes a group and its group verdicts from this device only (never
  /// affects other participants). Personal verdicts are untouched.
  Future<void> removeGroupFromDevice(String groupId) async {
    await db.transaction(() async {
      final List<GroupManifest> all = await readManifests();
      final List<GroupManifest> remaining =
          all.where((GroupManifest m) => m.groupId != groupId).toList();
      await _saveManifests(remaining);
      await (db.delete(db.verdicts)
            ..where((t) => t.space.equalsValue(Space.group) & t.groupId.equals(groupId)))
          .go();
      await (db.delete(db.productOrigins)
            ..where((t) => t.space.equalsValue(Space.group) & t.groupId.equals(groupId)))
          .go();
      // Group shopping lists belong to the group; leaving/removing the group
      // drops them from this device (personal lists are untouched, ADR-040).
      final List<ShoppingListRow> groupLists = await (db.select(db.shoppingLists)
            ..where(
              (t) => t.space.equalsValue(Space.group) & t.groupId.equals(groupId),
            ))
          .get();
      final Set<String> groupListIds =
          groupLists.map((ShoppingListRow r) => r.id).toSet();
      if (groupListIds.isNotEmpty) {
        await (db.delete(db.shoppingListItems)
              ..where((t) => t.listId.isIn(groupListIds)))
            .go();
        await (db.delete(db.shoppingLists)
              ..where((t) => t.id.isIn(groupListIds)))
            .go();
        final List<String> activeIds =
            List<String>.of(activeShoppingListIdsFromSettings(await _settingsMap()));
        if (activeIds.any(groupListIds.contains)) {
          activeIds.removeWhere(groupListIds.contains);
          final String current = (await getSetting(SettingKeys.activeShoppingListId)) ?? '';
          final String normalized = current.isNotEmpty && activeIds.contains(current)
              ? current
              : (activeIds.isEmpty ? '' : activeIds.last);
          await setSetting(
            SettingKeys.activeShoppingListIds,
            encodeActiveShoppingListIds(activeIds),
          );
          await setSetting(SettingKeys.activeShoppingListId, normalized);
        }
      }
      await (db.delete(db.groupFreshness)..where((t) => t.groupId.equals(groupId))).go();
      final Map<String, String> s = await _settingsMap();
      if ((s[SettingKeys.activeGroupId] ?? '') == groupId) {
        await setSetting(
          SettingKeys.activeGroupId,
          remaining.isEmpty ? '' : remaining.first.groupId,
        );
      }
    });
  }
}
