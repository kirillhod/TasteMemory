part of '../tastememory_repository.dart';

class _RepositoryCore {
  _RepositoryCore(
    this.db, {
    DateTime Function()? clock,
    Future<Directory> Function()? docsDirectory,
    DeviceIdentityGateway? deviceIdentity,
  }) : _clock = clock ?? DateTime.now,
       _docsDirectory = docsDirectory ?? getApplicationDocumentsDirectory,
       _deviceIdentity = deviceIdentity ?? const MethodChannelDeviceIdentity();

  final AppDatabase db;
  final DateTime Function() _clock;
  final Future<Directory> Function() _docsDirectory;
  final DeviceIdentityGateway _deviceIdentity;
  final Uuid _uuid = const Uuid();
  Directory? _docsDirCache;

  DateTime _now() => _clock().toUtc();

  Future<Directory> _ensureDocsDir() async => _docsDirCache ??= await _docsDirectory();

  /// SHA-256 of a local photo file (content-addressed transfer, ADR-026).
  /// Returns `null` when the path is empty/unreadable (never throws).
  static String? photoHashForPath(String? path) {
    if (path == null || path.trim().isEmpty) {
      return null;
    }
    try {
      final File file = File(path);
      if (!file.existsSync()) {
        return null;
      }
      return photoHashHex(file.readAsBytesSync());
    } on Object {
      return null;
    }
  }

  static String _photoExtension(Uint8List bytes) {
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'webp';
    }
    if (bytes.length >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return 'jpg';
    }
    if (bytes.length >= 4 && bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) {
      return 'png';
    }
    return 'img';
  }

  /// Stores photo bytes under `docs/photos/<sha256>.<ext>` and returns the path.
  /// Synchronous on purpose: called inside the import transaction; files are
  /// small compressed photos, and sync IO is deterministic in tests.
  String _storePhotoBytes(String hash, Uint8List bytes) {
    final Directory docs = _docsDirCache!;
    final Directory photosDir = Directory(p.join(docs.path, 'photos'));
    photosDir.createSync(recursive: true);
    final File file = File(p.join(photosDir.path, '$hash.${_photoExtension(bytes)}'));
    if (!file.existsSync()) {
      file.writeAsBytesSync(bytes, flush: true);
    }
    return file.path;
  }

  /// Synchronous lookup of the content-addressed local file `docs/photos/<hash>.<ext>`
  /// whose bytes match [hash]. Used inside the import transaction so a product
  /// keeps its photo even when the bundle carries no foreign `photo_path`.
  String? _storedPhotoPathSync(String? hash) {
    if (hash == null || hash.isEmpty || !isPhotoHashHex(hash)) {
      return null;
    }
    final Directory? docs = _docsDirCache;
    if (docs == null) {
      return null;
    }
    final Directory photosDir = Directory(p.join(docs.path, 'photos'));
    if (!photosDir.existsSync()) {
      return null;
    }
    for (final String ext in const <String>['webp', 'jpg', 'png', 'img']) {
      final File file = File(p.join(photosDir.path, '$hash.$ext'));
      if (!file.existsSync()) {
        continue;
      }
      try {
        if (photoHashHex(file.readAsBytesSync()) == hash) {
          return file.path;
        }
      } on Object {
        // Unreadable/corrupted photo: try the next extension.
      }
    }
    return null;
  }

  /// Reads stored photo bytes by their SHA-256 hash from `docs/photos/`.
  /// Returns `null` when the file is missing or its content no longer matches
  /// the hash (LAN sync serves photos by hash, ADR-026).
  Future<Uint8List?> storedPhotoBytes(String hash) async {
    if (!isPhotoHashHex(hash)) {
      return null;
    }
    final Directory docs = await _ensureDocsDir();
    final Directory photosDir = Directory(p.join(docs.path, 'photos'));
    if (photosDir.existsSync()) {
      for (final String ext in const <String>['webp', 'jpg', 'png', 'img']) {
        final File file = File(p.join(photosDir.path, '$hash.$ext'));
        if (!file.existsSync()) {
          continue;
        }
        try {
          final Uint8List bytes = await file.readAsBytes();
          if (photoHashHex(bytes) == hash) {
            return bytes;
          }
        } on Object {
          // Unreadable/corrupted photo: treat as missing.
        }
      }
    }
    // Locally picked photos keep a UUID file name; find them via the product.
    final List<ProductRow> rows = await (db.select(db.products)
          ..where((t) => t.photoHash.equals(hash)))
        .get();
    for (final ProductRow row in rows) {
      final String? path = row.photoPath;
      if (path == null || path.isEmpty) {
        continue;
      }
      try {
        final File file = File(path);
        if (!file.existsSync()) {
          continue;
        }
        final Uint8List bytes = await file.readAsBytes();
        if (photoHashHex(bytes) == hash) {
          return bytes;
        }
      } on Object {
        // Unreadable/corrupted photo: try the next row.
      }
    }
    return null;
  }

  /// Stores verified photo bytes under `docs/photos/<hash>.<ext>` (used by LAN
  /// sync uploads). Rejects bytes that do not match their SHA-256 hash.
  Future<String> storePhotoBytes(String hash, Uint8List bytes) async {
    if (!isPhotoHashHex(hash)) {
      throw ArgumentError.value(hash, 'hash', 'not a SHA-256 hex digest');
    }
    if (photoHashHex(bytes) != hash) {
      throw FormatException('Photo bytes do not match hash $hash');
    }
    await _ensureDocsDir();
    return _storePhotoBytes(hash, bytes);
  }

  /// Reads local photo bytes for all products of [products] that carry
  /// [Product.photoHash] and an existing [Product.photoPath] on this device.
  Map<String, Uint8List> collectPhotoBytes(Iterable<Product> products) {
    final Map<String, Uint8List> result = <String, Uint8List>{};
    for (final Product product in products) {
      final String? hash = product.photoHash;
      final String? path = product.photoPath;
      if (hash == null || hash.isEmpty || path == null || path.isEmpty || result.containsKey(hash)) {
        continue;
      }
      try {
        File file = File(path);
        if (!file.existsSync()) {
          final String? stored = _storedPhotoPathSync(hash);
          if (stored != null) {
            file = File(stored);
          }
        }
        if (file.existsSync()) {
          result[hash] = file.readAsBytesSync();
        }
      } on Object {
        // Missing/unreadable local photo: export metadata only for it.
      }
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Row <-> model mappers
  // ---------------------------------------------------------------------------

  Product _product(ProductRow r) => Product(
    localId: r.localId,
    gtin: r.gtin,
    name: r.name,
    brand: r.brand,
    photoPath: r.photoPath,
    photoHash: r.photoHash,
    imageUrl: r.imageUrl,
    ingredients: r.ingredients,
    allergens: r.allergens,
    quantity: r.quantity,
    categories: r.categories,
    manufacturer: r.manufacturer,
    origin: r.origin,
    source: r.source,
    userEdited: r.userEdited,
    schemaVersion: r.schemaVersion,
    createdAt: r.createdAt.toUtc(),
    updatedAt: r.updatedAt?.toUtc(),
  );

  Verdict _verdict(VerdictRow r) => Verdict(
    authorId: r.authorId,
    productRef: r.productRef,
    space: r.space,
    value: r.value,
    stars: r.stars,
    note: r.note,
    updatedAt: r.updatedAt.toUtc(),
    version: r.version,
    deleted: r.deleted,
    schemaVersion: r.schemaVersion,
  );

  CodeAlias _alias(CodeRow r) => CodeAlias(
    code: r.code,
    productRef: r.productRef,
    kind: r.kind,
    createdAt: r.createdAt.toUtc(),
    schemaVersion: r.schemaVersion,
  );

  AuthorProfile _author(AuthorRow r) => AuthorProfile(
    id: r.id,
    name: r.name,
    emoji: r.emoji,
    avatar: r.avatar,
  );

  ShoppingList _shoppingList(ShoppingListRow r) => ShoppingList(
    id: r.id,
    name: r.name,
    space: r.space,
    groupId: r.groupId,
    createdAt: r.createdAt.toUtc(),
    updatedAt: r.updatedAt.toUtc(),
    version: r.version,
    deleted: r.deleted,
    schemaVersion: r.schemaVersion,
  );

  ShoppingItem _shoppingItem(ShoppingItemRow r) => ShoppingItem(
    id: r.id,
    listId: r.listId,
    productRef: r.productRef,
    qtyNeeded: r.qtyNeeded,
    unit: r.unit,
    assigneeId: r.assigneeId,
    note: r.note,
    sortOrder: r.sortOrder,
    takenQty: r.takenQty,
    createdAt: r.createdAt.toUtc(),
    updatedAt: r.updatedAt.toUtc(),
    version: r.version,
    deleted: r.deleted,
    schemaVersion: r.schemaVersion,
  );

  ShoppingListsCompanion _shoppingListCompanion(ShoppingList l) =>
      ShoppingListsCompanion.insert(
        id: l.id,
        name: l.name,
        space: l.space,
        groupId: Value<String>(l.groupId),
        createdAt: l.createdAt,
        updatedAt: l.updatedAt,
        version: Value<int>(l.version),
        deleted: Value<bool>(l.deleted),
        schemaVersion: Value<int>(l.schemaVersion),
      );

  ShoppingListItemsCompanion _shoppingItemCompanion(ShoppingItem i) =>
      ShoppingListItemsCompanion.insert(
        id: i.id,
        listId: i.listId,
        productRef: i.productRef,
        qtyNeeded: Value<int>(i.qtyNeeded),
        unit: Value<String?>(i.unit),
        assigneeId: Value<String?>(i.assigneeId),
        note: Value<String?>(i.note),
        sortOrder: Value<int>(i.sortOrder),
        takenQty: Value<int>(i.takenQty),
        createdAt: i.createdAt,
        updatedAt: i.updatedAt,
        version: Value<int>(i.version),
        deleted: Value<bool>(i.deleted),
        schemaVersion: Value<int>(i.schemaVersion),
      );

  ProductsCompanion _productCompanion(Product p) => ProductsCompanion.insert(
    ref: p.ref,
    localId: p.localId,
    gtin: Value<String?>(p.gtin),
    name: p.name,
    brand: Value<String?>(p.brand),
    photoPath: Value<String?>(p.photoPath),
    photoHash: Value<String?>(p.photoHash),
    imageUrl: Value<String?>(p.imageUrl),
    ingredients: Value<String?>(p.ingredients),
    allergens: Value<String?>(p.allergens),
    quantity: Value<String?>(p.quantity),
    categories: Value<String?>(p.categories),
    manufacturer: Value<String?>(p.manufacturer),
    origin: Value<String?>(p.origin),
    source: p.source,
    userEdited: Value<bool>(p.userEdited),
    schemaVersion: Value<int>(p.schemaVersion),
    createdAt: p.createdAt,
    updatedAt: Value<DateTime?>(p.updatedAt),
  );

  VerdictsCompanion _verdictCompanion(Verdict v, {String groupId = ''}) => VerdictsCompanion.insert(
    authorId: v.authorId,
    productRef: v.productRef,
    space: v.space,
    groupId: Value<String>(groupId),
    value: v.value,
    stars: Value<int?>(v.stars),
    note: Value<String?>(v.note),
    updatedAt: v.updatedAt,
    version: v.version,
    deleted: Value<bool>(v.deleted),
    schemaVersion: Value<int>(v.schemaVersion),
  );

  CodeAlias? _aliasOrNull(CodeRow? r) => r == null ? null : _alias(r);

  // ---------------------------------------------------------------------------
  // Watch streams (whole-table streams; the data set is personal-scale and the
  // UI derives filtered views in memory — a 1000-product search stays far
  // below the 200 ms budget).
  // ---------------------------------------------------------------------------

  Stream<List<Product>> watchProducts() =>
      db.select(db.products).watch().map((List<ProductRow> rows) => rows.map(_product).toList());

  Stream<List<Verdict>> watchVerdicts() =>
      db.select(db.verdicts).watch().map((List<VerdictRow> rows) => rows.map(_verdict).toList());

  /// Stream of verdicts for the active context only: personal rows, or group
  /// rows of [groupId] (empty/null groupId with Space.group -> none).
  Stream<List<Verdict>> watchVerdictsFor({required Space space, String? groupId}) {
    final query = db.select(db.verdicts)
      ..where(
        (t) => space == Space.personal
            ? t.space.equalsValue(Space.personal)
            : t.space.equalsValue(Space.group) & t.groupId.equals(groupId ?? ''),
      );
    return query.watch().map((List<VerdictRow> rows) => rows.map(_verdict).toList());
  }

  Stream<List<CodeAlias>> watchAliases() =>
      db.select(db.productCodes).watch().map((List<CodeRow> rows) => rows.map(_alias).toList());

  Stream<List<TryEntry>> watchTryItems() => db.select(db.tryItems).watch().map(
    (List<TryRow> rows) => rows
        .map(
          (TryRow r) => TryEntry(productRef: r.productRef, addedAt: r.addedAt, status: r.status),
        )
        .toList(),
  );

  Stream<List<AuthorProfile>> watchAuthors() =>
      db.select(db.knownAuthors).watch().map((List<AuthorRow> rows) => rows.map(_author).toList());

  /// Freshness timestamps per group: groupId -> authorId -> last received at
  /// (ADR-034: opinions of different groups never share one timestamp).
  Stream<Map<String, Map<String, DateTime>>> watchGroupFreshness() =>
      db.select(db.groupFreshness).watch().map((List<GroupFreshnessRow> rows) {
        final Map<String, Map<String, DateTime>> result = <String, Map<String, DateTime>>{};
        for (final GroupFreshnessRow row in rows) {
          (result[row.groupId] ??= <String, DateTime>{})[row.authorId] = row.lastReceivedAt.toUtc();
        }
        return result;
      });

  Stream<Map<String, String>> watchSettings() => db.select(db.settings).watch().map(
    (List<SettingRow> rows) => <String, String>{
      for (final SettingRow row in rows) row.key: row.value,
    },
  );

  Future<String?> getSetting(String key) async {
    final SettingRow? row = await (db.select(db.settings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    await db
        .into(db.settings)
        .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
  }

  /// Persists the active-trip id set, normalizing the legacy single-id
  /// pointer to an id that still exists (or the latest one).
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

  /// Purges group-scoped data of removed/left-out members (verdicts,
  /// freshness timestamps and shopping-line assignees) for one group.
  Future<void> _purgeRemovedMembers(
    String groupId,
    Set<String> memberIds,
  ) async {
    if (memberIds.isEmpty || groupId.isEmpty) {
      return;
    }
    await (db.delete(db.verdicts)..where(
          (t) =>
              t.space.equalsValue(Space.group) &
              t.groupId.equals(groupId) &
              t.authorId.isIn(memberIds),
        ))
        .go();
    await (db.delete(db.groupFreshness)
          ..where(
            (t) => t.groupId.equals(groupId) & t.authorId.isIn(memberIds),
          ))
        .go();
    final List<ShoppingListRow> groupLists = await (db.select(db.shoppingLists)
          ..where(
            (t) => t.space.equalsValue(Space.group) & t.groupId.equals(groupId),
          ))
        .get();
    final Set<String> listIds = groupLists.map((ShoppingListRow r) => r.id).toSet();
    if (listIds.isNotEmpty) {
      await (db.update(db.shoppingListItems)
            ..where(
              (t) => t.listId.isIn(listIds) & t.assigneeId.isIn(memberIds),
            ))
          .write(const ShoppingListItemsCompanion(assigneeId: Value<String?>(null)));
    }
  }

  Future<bool> isOnboarded() async =>
      await getSetting(SettingKeys.onboardingDone) == '1' &&
      await getSetting(SettingKeys.profileId) != null;

  /// Creates "me" (if missing) and stores onboarding choices.
  Future<AuthorProfile> completeOnboarding({
    required String name,
    required String emoji,
    required bool withFamily,
  }) async {
    return db.transaction(() async {
      final DateTime now = _now();
      String? id = await getSetting(SettingKeys.profileId);
      final String cleanName = name.trim().isEmpty ? 'Я' : name.trim();
      if (id == null) {
        id = await _newAuthorId();
        await db.into(db.knownAuthors).insert(
          KnownAuthorsCompanion.insert(
            id: id,
            name: cleanName,
            emoji: Value<String>(emoji),
            updatedAt: now,
          ),
        );
        await setSetting(SettingKeys.profileId, id);
      }
      await _writeOnboardingDefaults(now: now, withFamily: withFamily);
      return AuthorProfile(id: id, name: cleanName, emoji: emoji);
    });
  }

  /// Stable device-derived author id when ANDROID_ID is available (ADR-048),
  /// otherwise a random UUID (tests, unsupported platforms).
  Future<String> _newAuthorId() async {
    final String? androidId = await _deviceIdentity.androidId();
    if (androidId == null || androidId.trim().isEmpty) {
      return _uuid.v4();
    }
    return authorIdFromAndroidId(androidId);
  }

  Future<void> _writeOnboardingDefaults({
    required DateTime now,
    required bool withFamily,
  }) async {
    await setSetting(SettingKeys.onboardingDone, '1');
    await setSetting(
      SettingKeys.defaultSpace,
      (withFamily ? Space.group : Space.personal).name,
    );
    await _setDefault(SettingKeys.reminderEnabled, '1');
    await _setDefault(SettingKeys.reminderStartMinute, '${ReminderWindow.defaultStartMinutes}');
    await _setDefault(SettingKeys.reminderEndMinute, '${ReminderWindow.defaultEndMinutes}');
    await _setDefault(
      SettingKeys.backupReminderBaseline,
      now.toUtc().toIso8601String(),
    );
    await _setDefault(
      SettingKeys.verdictVersionFloor,
      now.millisecondsSinceEpoch.toString(),
    );
  }

  Future<void> _setDefault(String key, String value) async {
    if (await getSetting(key) == null) {
      await setSetting(key, value);
    }
  }

  /// Version counter floor (epoch ms at profile creation, ADR-048). New
  /// verdict rows start at least here so a reinstall with the same stable
  /// author id cannot write versions below its old group data.
  Future<int> _versionFloor() async {
    final String? raw = await getSetting(SettingKeys.verdictVersionFloor);
    final int? parsed = raw == null ? null : int.tryParse(raw);
    if (parsed != null && parsed > 0) {
      return parsed;
    }
    final int fallback = _now().millisecondsSinceEpoch;
    await setSetting(SettingKeys.verdictVersionFloor, fallback.toString());
    return fallback;
  }

  Future<int> _nextVersion(int? prev) async {
    final int floor = await _versionFloor();
    final int next = (prev ?? 0) + 1;
    return next > floor ? next : floor;
  }

  Future<AuthorProfile?> myProfile() async {
    final String? id = await getSetting(SettingKeys.profileId);
    if (id == null) {
      return null;
    }
    final AuthorRow? row =
        await (db.select(db.knownAuthors)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _author(row);
  }

  Future<AuthorProfile> _requireProfile() async {
    final AuthorProfile? me = await myProfile();
    if (me == null) {
      throw StateError('Profile is not created yet (onboarding not finished)');
    }
    return me;
  }

  /// Context where writes go right now, mirroring the provider fallback rule:
  /// personal when no group exists, otherwise the active space/group.
  Future<({Space space, String groupId})> _writeContext() async {
    final Map<String, String> s = await _settingsMap();
    final List<GroupManifest> manifests = _manifestsFromSettings(s);
    final String? selection = s[SettingKeys.activeSpace];
    final Space active;
    if (selection == Space.group.name) {
      active = Space.group;
    } else if (selection == Space.personal.name) {
      active = Space.personal;
    } else if (s[SettingKeys.defaultSpace] == Space.group.name) {
      active = Space.group;
    } else {
      active = Space.personal;
    }
    if (active == Space.group && manifests.isNotEmpty) {
      return (space: Space.group, groupId: _activeGroupIdFromSettings(s)!);
    }
    return (space: Space.personal, groupId: '');
  }

  /// Records that a product card lives in a context (creation context or an
  /// explicit share). Idempotent: existing pairs are kept (ADR-077).
  Future<void> _ensureProductOrigin(
    String productRef, {
    Space? space,
    String? groupId,
  }) async {
    final ({Space space, String groupId}) ctx =
        space == null ? await _writeContext() : (space: space, groupId: groupId ?? '');
    final String gid = ctx.space == Space.group ? ctx.groupId : '';
    final ProductOriginRow? existing = await (db.select(db.productOrigins)
          ..where(
            (t) =>
                t.productRef.equals(productRef) &
                t.space.equalsValue(ctx.space) &
                t.groupId.equals(gid),
          ))
        .getSingleOrNull();
    if (existing != null) {
      return;
    }
    await db.into(db.productOrigins).insertOnConflictUpdate(
      ProductOriginsCompanion.insert(
        productRef: productRef,
        space: ctx.space,
        groupId: Value<String>(gid),
      ),
    );
  }

  Stream<Map<String, Set<({Space space, String groupId})>>> watchProductOrigins() =>
      db.select(db.productOrigins).watch().map((List<ProductOriginRow> rows) {
        final Map<String, Set<({Space space, String groupId})>> map =
            <String, Set<({Space space, String groupId})>>{};
        for (final ProductOriginRow r in rows) {
          (map[r.productRef] ??= <({Space space, String groupId})>{}).add(
            (space: r.space, groupId: r.groupId),
          );
        }
        return map;
      });

  /// Single read-only guard for group writes: an active editor/owner of the
  /// target group may write, viewer/left/removed/non-members may not, and an
  /// explicit unknown [groupId] is rejected instead of falling back to another
  /// group. A null or empty [groupId] targets the active group.
  Future<void> _ensureCanWriteGroup(String? groupId) async {
    final Map<String, String> s = await _settingsMap();
    final List<GroupManifest> all = _manifestsFromSettings(s);
    final String? wanted = (groupId == null || groupId.isEmpty)
        ? _activeGroupIdFromSettings(s)
        : groupId;
    if (wanted == null || wanted.isEmpty) {
      throw StateError('No group yet');
    }
    GroupManifest? manifest;
    for (final GroupManifest m in all) {
      if (m.groupId == wanted) {
        manifest = m;
        break;
      }
    }
    if (manifest == null) {
      throw StateError('Unknown group');
    }
    final AuthorProfile me = await _requireProfile();
    _assertCanWriteGroup(manifest, me);
  }

  /// Role check of [me] against an already loaded [manifest].
  void _assertCanWriteGroup(GroupManifest manifest, AuthorProfile me) {
    final GroupMember? member = manifest.memberById(me.id);
    if (member == null) {
      throw StateError('Not a member of the group');
    }
    if (member.removedAt != null) {
      throw StateError('Removed from the group');
    }
    if (member.leftAt != null) {
      throw StateError('Left the group');
    }
    if (member.role == MemberRole.viewer) {
      throw StateError('Viewer cannot write to the group');
    }
  }

  /// Read-only guard for the context where writes go right now (Personal is
  /// always writable; a read-only group blocks product/shopping edits).
  Future<void> _ensureCanWriteCurrentContext() async {
    final ({Space space, String groupId}) ctx = await _writeContext();
    if (ctx.space == Space.group) {
      await _ensureCanWriteGroup(ctx.groupId);
    }
  }

  Future<Map<String, String>> _settingsMap() async {
    final List<SettingRow> rows = await db.select(db.settings).get();
    return <String, String>{for (final SettingRow row in rows) row.key: row.value};
  }

  Future<VerdictRow?> _verdictRow(
    String authorId,
    String productRef,
    Space space, [
    String groupId = '',
  ]) {
    final String gid = space == Space.personal ? '' : groupId;
    return (db.select(db.verdicts)
          ..where(
            (t) =>
                t.authorId.equals(authorId) &
                t.productRef.equals(productRef) &
                t.space.equalsValue(space) &
                t.groupId.equals(gid),
          ))
        .getSingleOrNull();
  }

  Future<Verdict?> _verdictByKey(
    String authorId,
    String productRef,
    Space space, [
    String groupId = '',
  ]) async {
    final VerdictRow? row = await _verdictRow(authorId, productRef, space, groupId);
    return row == null ? null : _verdict(row);
  }
}
