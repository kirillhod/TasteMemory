import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import '../gtin/gtin.dart';
import '../models/models.dart';
import '../sync_core/export_format.dart';
import '../sync_core/invite.dart';
import '../sync_core/merge.dart';
import 'setting_keys.dart';

/// Result of a dry-run import preview (nothing is written to the database).
class ImportPreview {
  const ImportPreview({
    required this.bundle,
    required this.newProducts,
    required this.updatedProducts,
    required this.newVerdicts,
    required this.updatedVerdicts,
    required this.unchangedVerdicts,
    required this.newAuthors,
    required this.changedAliases,
    required this.createsGroup,
    required this.mergesForeignGroup,
  });

  final ExportBundle bundle;
  final int newProducts;
  final int updatedProducts;
  final int newVerdicts;
  final int updatedVerdicts;
  final int unchangedVerdicts;
  final int newAuthors;
  final int changedAliases;

  /// No local group yet: the imported manifest will be adopted (me → owner).
  final bool createsGroup;

  /// A group manifest exists locally and the bundle belongs to another group.
  final bool mergesForeignGroup;

  int get totalVerdicts => newVerdicts + updatedVerdicts + unchangedVerdicts;

  bool get isGroup => bundle.exportKind == ExportKind.group;
}

/// Counts of what an import actually changed.
class ImportResult {
  const ImportResult({
    required this.productsAdded,
    required this.productsUpdated,
    required this.verdictsAdded,
    required this.verdictsUpdated,
    required this.authorsAdded,
    required this.aliasesChanged,
    required this.groupCreated,
    required this.groupMerged,
  });

  final int productsAdded;
  final int productsUpdated;
  final int verdictsAdded;
  final int verdictsUpdated;
  final int authorsAdded;
  final int aliasesChanged;
  final bool groupCreated;
  final bool groupMerged;
}

/// Result of adding a product to a shopping list: either a new line was
/// created or the quantity of an existing line was increased.
class ShoppingAddResult {
  const ShoppingAddResult({required this.item, required this.created});

  final ShoppingItem item;
  final bool created;
}

/// Sentinel for optional nullable parameters: omitted means "keep existing".
const Object _unsetValue = Object();

/// Single gateway to local data. Everything is local and offline; sync is not
/// implemented in Phase 1 — imports/exports of open JSON bundles are.
///
/// Ownership invariant (§3.1): methods that write verdicts never take an
/// author id — they always write as the current profile ("me"). Other authors'
/// verdicts can only enter through [importBundle].
class TasteMemoryRepository {
  TasteMemoryRepository(
    this.db, {
    DateTime Function()? clock,
    Future<Directory> Function()? docsDirectory,
  }) : _clock = clock ?? DateTime.now,
       _docsDirectory = docsDirectory ?? getApplicationDocumentsDirectory;

  final AppDatabase db;
  final DateTime Function() _clock;
  final Future<Directory> Function() _docsDirectory;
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
      return sha256.convert(file.readAsBytesSync()).toString();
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

  /// Reads stored photo bytes by their SHA-256 hash from `docs/photos/`.
  /// Returns `null` when the file is missing or its content no longer matches
  /// the hash (LAN sync serves photos by hash, ADR-026).
  Future<Uint8List?> storedPhotoBytes(String hash) async {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hash)) {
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
          if (sha256.convert(bytes).toString() == hash) {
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
        if (sha256.convert(bytes).toString() == hash) {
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
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hash)) {
      throw ArgumentError.value(hash, 'hash', 'not a SHA-256 hex digest');
    }
    if (sha256.convert(bytes).toString() != hash) {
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
        final File file = File(path);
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
    lastReceivedAt: r.lastReceivedAt?.toUtc(),
  );

  ShoppingList _shoppingList(ShoppingListRow r) => ShoppingList(
    id: r.id,
    name: r.name,
    space: r.space,
    groupId: r.groupId,
    createdAt: r.createdAt.toUtc(),
    updatedAt: r.updatedAt.toUtc(),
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
    schemaVersion: r.schemaVersion,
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

  /// Parses all local group manifests from settings (ADR-031). Falls back to
  /// the legacy single manifest key for databases upgraded from v3.
  static List<GroupManifest> manifestsFromSettings(Map<String, String> s) {
    final String? raw = s[SettingKeys.groupManifests];
    final List<GroupManifest> result = <GroupManifest>[];
    if (raw != null) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map) {
          for (final Object? value in decoded.values) {
            if (value is Map) {
              result.add(GroupManifest.fromJson(Map<String, dynamic>.from(value)));
            }
          }
        }
      } on Object {
        // Ignore broken map; legacy fallback below still tries.
      }
    }
    if (result.isEmpty) {
      final String? legacy = s[SettingKeys.groupManifest];
      if (legacy != null) {
        try {
          result.add(GroupManifest.fromJson(jsonDecode(legacy) as Map<String, dynamic>));
        } on Object {
          // Broken legacy manifest -> no groups.
        }
      }
    }
    return result;
  }

  static String? activeGroupIdFromSettings(Map<String, String> s) {
    final List<GroupManifest> manifests = manifestsFromSettings(s);
    if (manifests.isEmpty) {
      return null;
    }
    final String? saved = s[SettingKeys.activeGroupId];
    if (saved != null && saved.isNotEmpty) {
      for (final GroupManifest m in manifests) {
        if (m.groupId == saved) {
          return saved;
        }
      }
    }
    return manifests.first.groupId;
  }

  Stream<GroupManifest?> watchManifest() =>
      watchSettings().map((Map<String, String> s) => _manifestFromSettings(s));

  GroupManifest? _manifestFromSettings(Map<String, String> s) {
    final List<GroupManifest> all = manifestsFromSettings(s);
    if (all.isEmpty) {
      return null;
    }
    final String? active = activeGroupIdFromSettings(s);
    for (final GroupManifest m in all) {
      if (m.groupId == active) {
        return m;
      }
    }
    return all.first;
  }

  // ---------------------------------------------------------------------------
  // Settings & profile
  // ---------------------------------------------------------------------------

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
        id = _uuid.v4();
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
      await setSetting(SettingKeys.onboardingDone, '1');
      await setSetting(
        SettingKeys.defaultSpace,
        (withFamily ? Space.group : Space.personal).name,
      );
      await _setDefault(SettingKeys.reminderEnabled, '1');
      await _setDefault(SettingKeys.reminderStartHour, '19');
      await _setDefault(SettingKeys.reminderEndHour, '21');
      return AuthorProfile(id: id, name: cleanName, emoji: emoji);
    });
  }

  Future<void> _setDefault(String key, String value) async {
    if (await getSetting(key) == null) {
      await setSetting(key, value);
    }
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

  /// Updates my profile. [avatar] is a small JPEG data URI or `null` to
  /// remove the photo; omit it to keep the current avatar.
  Future<void> updateProfile({
    required String name,
    required String emoji,
    Object? avatar = _unsetValue,
  }) async {
    await db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final DateTime now = _now();
      final String cleanName = name.trim().isEmpty ? me.name : name.trim();
      final String? nextAvatar = identical(avatar, _unsetValue) ? me.avatar : avatar as String?;
      await (db.update(db.knownAuthors)..where((t) => t.id.equals(me.id))).write(
        KnownAuthorsCompanion(
          name: Value<String>(cleanName),
          emoji: Value<String>(emoji),
          avatar: Value<String?>(nextAvatar),
          updatedAt: Value<DateTime>(now),
        ),
      );
      final List<GroupManifest> manifests = manifestsFromSettings(await _settingsMap());
      for (final GroupManifest m in manifests) {
        if (m.memberById(me.id) == null) {
          continue;
        }
        final List<GroupMember> members = m.members
            .map(
              (GroupMember x) => x.id == me.id
                  ? x.copyWith(name: cleanName, emoji: emoji, avatar: nextAvatar)
                  : x,
            )
            .toList();
        await _saveManifest(m.copyWith(members: members));
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Group manifests (multiple groups, ADR-031)
  // ---------------------------------------------------------------------------

  Future<Map<String, String>> _settingsMap() async {
    final List<SettingRow> rows = await db.select(db.settings).get();
    return <String, String>{for (final SettingRow row in rows) row.key: row.value};
  }

  Future<List<GroupManifest>> readManifests() async =>
      manifestsFromSettings(await _settingsMap());

  Future<GroupManifest?> readManifest({String? groupId}) async {
    final Map<String, String> s = await _settingsMap();
    final List<GroupManifest> all = manifestsFromSettings(s);
    if (all.isEmpty) {
      return null;
    }
    final String? wanted = groupId ?? activeGroupIdFromSettings(s);
    for (final GroupManifest m in all) {
      if (m.groupId == wanted) {
        return m;
      }
    }
    return all.first;
  }

  Future<void> _saveManifest(GroupManifest manifest) async {
    final Map<String, String> s = await _settingsMap();
    final List<GroupManifest> all = manifestsFromSettings(s);
    final Map<String, Object?> map = <String, Object?>{
      for (final GroupManifest m in all) m.groupId: m.toJson(),
    };
    map[manifest.groupId] = manifest.toJson();
    await setSetting(SettingKeys.groupManifests, jsonEncode(map));
  }

  Future<void> _saveManifests(List<GroupManifest> manifests) async {
    final Map<String, Object?> map = <String, Object?>{
      for (final GroupManifest m in manifests) m.groupId: m.toJson(),
    };
    await setSetting(SettingKeys.groupManifests, jsonEncode(map));
  }

  Future<void> setActiveGroup(String? groupId) async {
    if (groupId == null || groupId.isEmpty) {
      await setSetting(SettingKeys.activeGroupId, '');
      return;
    }
    final List<GroupManifest> all = await readManifests();
    if (!all.any((GroupManifest m) => m.groupId == groupId)) {
      throw ArgumentError.value(groupId, 'groupId', 'unknown group');
    }
    await setSetting(SettingKeys.activeGroupId, groupId);
  }

  Future<void> setActiveSpace(Space space) async {
    await setSetting(SettingKeys.activeSpace, space.name);
  }

  /// Group id that background LAN sync should use, or `null` when the active
  /// context is Personal (or there is no group). Mirrors the provider logic of
  /// active space (persisted `active_space`, else onboarding default).
  Future<String?> activeSyncGroupId() async {
    final Map<String, String> s = await _settingsMap();
    final List<GroupManifest> all = manifestsFromSettings(s);
    if (all.isEmpty) {
      return null;
    }
    final String spaceRaw =
        s[SettingKeys.activeSpace] ?? s[SettingKeys.defaultSpace] ?? Space.personal.name;
    if (spaceRaw != Space.group.name) {
      return null;
    }
    return activeGroupIdFromSettings(s);
  }

  Future<GroupManifest> createGroup({required String name, bool createNew = false}) async {
    return db.transaction(() async {
      if (!createNew) {
        final GroupManifest? existing = await readManifest();
        if (existing != null) {
          return existing;
        }
      }
      final AuthorProfile me = await _requireProfile();
      final DateTime now = _now();
      final GroupManifest manifest = GroupManifest(
        groupId: _uuid.v4(),
        name: name.trim().isEmpty ? 'Группа' : name.trim(),
        key: _randomKey(),
        members: <GroupMember>[
          GroupMember(
            id: me.id,
            name: me.name,
            emoji: me.emoji,
            avatar: me.avatar,
            role: MemberRole.owner,
            joinedAt: now,
          ),
        ],
        nameUpdatedAt: now,
      );
      await _saveManifest(manifest);
      await setSetting(SettingKeys.activeGroupId, manifest.groupId);
      await setActiveSpace(Space.group);
      return manifest;
    });
  }

  /// Joins a group from a QR/file [invite] (S6.3/S6.7, ADR-031).
  ///
  /// Adds a new group (me as editor) or, if this group is already known,
  /// rejoins it (clears `left_at` and refreshes my profile fields). The joined
  /// group becomes the active context.
  Future<GroupManifest> joinGroup(Invite invite) async {
    final String groupId = invite.groupId.trim();
    final String key = invite.key.trim();
    final String groupName = invite.groupName.trim().isEmpty ? 'Группа' : invite.groupName.trim();
    if (groupId.isEmpty || key.isEmpty) {
      throw ArgumentError('Broken invite: group_id and key are required');
    }
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final DateTime now = _now();
      final List<GroupManifest> all = await readManifests();
      GroupManifest? existing;
      for (final GroupManifest m in all) {
        if (m.groupId == groupId) {
          existing = m;
          break;
        }
      }
      if (existing != null) {
        if (existing.key != key) {
          throw ArgumentError('Invite key does not match the group');
        }
        final GroupMember? mine = existing.memberById(me.id);
        final List<GroupMember> members = existing.members
            .map(
              (GroupMember m) => m.id == me.id
                  ? m.copyWith(name: me.name, emoji: me.emoji, avatar: me.avatar, leftAt: null)
                  : m,
            )
            .toList();
        if (mine == null) {
          members.add(
            GroupMember(
              id: me.id,
              name: me.name,
              emoji: me.emoji,
              avatar: me.avatar,
              role: MemberRole.editor,
              joinedAt: now,
            ),
          );
        }
        final GroupManifest updated = existing.copyWith(members: members);
        if (jsonEncode(updated.toJson()) != jsonEncode(existing.toJson())) {
          await _saveManifest(updated);
        }
        await setSetting(SettingKeys.activeGroupId, groupId);
        await setActiveSpace(Space.group);
        return updated;
      }
      final GroupManifest manifest = GroupManifest(
        groupId: groupId,
        name: groupName,
        key: key,
        members: <GroupMember>[
          GroupMember(
            id: me.id,
            name: me.name,
            emoji: me.emoji,
            avatar: me.avatar,
            role: MemberRole.editor,
            joinedAt: now,
          ),
        ],
        nameUpdatedAt: now,
      );
      await _saveManifest(manifest);
      await setSetting(SettingKeys.activeGroupId, groupId);
      await setActiveSpace(Space.group);
      return manifest;
    });
  }

  /// Changes a member's soft role. Only an active owner may do this; the owner
  /// role itself is not assignable/demotable here (SPEC S6.7 soft roles).
  Future<GroupManifest> updateMemberRole({
    required String memberId,
    required MemberRole role,
  }) async {
    if (role == MemberRole.owner) {
      throw ArgumentError.value(role, 'role', 'owner role cannot be assigned');
    }
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final GroupManifest? manifest = await readManifest();
      if (manifest == null) {
        throw StateError('No group yet');
      }
      final GroupMember? actor = manifest.memberById(me.id);
      if (actor == null || actor.leftAt != null || actor.role != MemberRole.owner) {
        throw StateError('Only the owner can change roles');
      }
      final GroupMember? target = manifest.memberById(memberId);
      if (target == null) {
        throw ArgumentError.value(memberId, 'memberId', 'unknown member');
      }
      if (target.id == me.id || target.role == MemberRole.owner) {
        throw StateError('The owner role cannot be changed');
      }
      final DateTime now = _now();
      final GroupManifest updated = manifest.copyWith(
        members: manifest.members
            .map((GroupMember m) => m.id == memberId ? m.copyWith(role: role, roleUpdatedAt: now) : m)
            .toList(),
      );
      await _saveManifest(updated);
      return updated;
    });
  }

  /// S6.7 leave: my data stays, my member record gets `left_at` (badge).
  Future<GroupManifest> leaveGroup({String? groupId}) async {
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final GroupManifest? manifest = await readManifest(groupId: groupId);
      if (manifest == null) {
        throw StateError('No group yet');
      }
      final GroupMember? mine = manifest.memberById(me.id);
      if (mine == null) {
        throw StateError('Not a group member');
      }
      if (mine.leftAt != null) {
        return manifest;
      }
      final GroupManifest updated = manifest.copyWith(
        members: manifest.members
            .map((GroupMember m) => m.id == me.id ? m.copyWith(leftAt: _now()) : m)
            .toList(),
      );
      await _saveManifest(updated);
      return updated;
    });
  }

  /// S6.7 rejoin: clears my `left_at` badge and refreshes my profile fields.
  Future<GroupManifest> rejoinGroup({String? groupId}) async {
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final GroupManifest? manifest = await readManifest(groupId: groupId);
      if (manifest == null) {
        throw StateError('No group yet');
      }
      final DateTime now = _now();
      final GroupMember? mine = manifest.memberById(me.id);
      final List<GroupMember> members = manifest.members
          .map(
            (GroupMember m) => m.id == me.id
                ? m.copyWith(
                    name: me.name,
                    emoji: me.emoji,
                    avatar: me.avatar,
                    leftAt: null,
                  )
                : m,
          )
          .toList();
      if (mine == null) {
        members.add(
          GroupMember(
            id: me.id,
            name: me.name,
            emoji: me.emoji,
            avatar: me.avatar,
            role: MemberRole.editor,
            joinedAt: now,
          ),
        );
      }
      final GroupManifest updated = manifest.copyWith(members: members);
      await _saveManifest(updated);
      return updated;
    });
  }

  Future<void> _ensureCanWriteGroup(AuthorProfile me, [String? groupId]) async {
    final GroupManifest? manifest = await readManifest(groupId: groupId);
    if (manifest == null) {
      return;
    }
    final GroupMember? member = manifest.memberById(me.id);
    if (member == null) {
      throw StateError('Not a member of the group');
    }
    if (member.leftAt != null) {
      throw StateError('Left the group');
    }
    if (member.role == MemberRole.viewer) {
      throw StateError('Viewer cannot write to the group');
    }
  }

  /// Renames the local group. The group id and invite key never change; a
  /// timestamp lets other devices of the same group pick the newer name on sync.
  Future<GroupManifest> updateGroupName(String name, {String? groupId}) async {
    final String clean = name.trim();
    if (clean.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty group name');
    }
    return db.transaction(() async {
      final GroupManifest? manifest = await readManifest(groupId: groupId);
      if (manifest == null) {
        throw StateError('No group yet');
      }
      final GroupManifest updated = manifest.copyWith(name: clean, nameUpdatedAt: _now());
      await _saveManifest(updated);
      return updated;
    });
  }

  String _randomKey() {
    final Random rnd = Random.secure();
    return List<String>.generate(
      16,
      (int _) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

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
    String? photoPath,
  }) async {
    final DateTime now = _now();
    String? gtin;
    if (gtin14 != null) {
      if (!isValidGtin(gtin14) || gtin14.length != 14) {
        throw ArgumentError.value(gtin14, 'gtin14', 'not a valid GTIN-14');
      }
      gtin = gtin14;
      final Product? existing = await productByRef(gtin);
      if (existing != null) {
        return existing;
      }
    }
    final String localId = _uuid.v4();
    final Product product = Product(
      localId: localId,
      gtin: gtin,
      name: name.trim().isEmpty ? 'Товар' : name.trim(),
      photoPath: photoPath,
      photoHash: photoHashForPath(photoPath),
      source: gtin != null ? ProductSource.off : ProductSource.manual,
      createdAt: now,
      updatedAt: now,
    );
    await db.into(db.products).insert(_productCompanion(product));
    return product;
  }

  /// Creates a manual product (S8) and optionally binds its first extra code.
  Future<Product> createManualProduct({
    required String name,
    String? photoPath,
    String? bindCode,
    CodeKind bindKind = CodeKind.extra,
  }) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty product name');
    }
    return db.transaction(() async {
      final DateTime now = _now();
      final String id = _uuid.v4();
      final Product product = Product(
        localId: id,
        name: cleanName,
        photoPath: photoPath,
        photoHash: photoHashForPath(photoPath),
        source: ProductSource.manual,
        createdAt: now,
        updatedAt: now,
      );
      await db.into(db.products).insert(_productCompanion(product));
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

  /// Edits product info (name, brand, photo). Never changes the product key.
  /// Omitted optional fields keep their current values; pass `null` to clear.
  Future<Product> updateProduct({
    required String ref,
    required String name,
    Object? brand = _unsetValue,
    Object? photoPath = _unsetValue,
  }) async {
    final Product? existing = await productByRef(ref);
    if (existing == null) {
      throw ArgumentError.value(ref, 'ref', 'unknown product');
    }
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty product name');
    }
    final String? rawBrand = identical(brand, _unsetValue) ? existing.brand : brand as String?;
    final String? cleanBrand = rawBrand == null || rawBrand.trim().isEmpty ? null : rawBrand.trim();
    final String? nextPhoto = identical(photoPath, _unsetValue) ? existing.photoPath : photoPath as String?;
    final String? nextPhotoHash = nextPhoto == existing.photoPath
        ? existing.photoHash ?? photoHashForPath(nextPhoto)
        : photoHashForPath(nextPhoto);
    final Product updated = existing.copyWith(
      name: cleanName,
      brand: cleanBrand,
      photoPath: nextPhoto,
      photoHash: nextPhotoHash,
      updatedAt: _now(),
    );
    await db.into(db.products).insertOnConflictUpdate(_productCompanion(updated));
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
      await (db.delete(db.products)..where((t) => t.ref.equals(ref))).go();
    });
    final String? photoPath = existing.photoPath;
    if (photoPath != null && photoPath.isNotEmpty) {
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
    return db.transaction(() async {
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
          await (db.update(db.shoppingListItems)..where((t) => t.id.equals(row.id))).write(
            ShoppingListItemsCompanion(
              productRef: Value<String>(keepRef),
              updatedAt: Value<DateTime>(mergeNow),
              version: Value<int>(row.version + 1),
            ),
          );
        } else {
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
              version: Value<int>(existing.version + 1),
            ),
          );
          await (db.delete(db.shoppingListItems)..where((t) => t.id.equals(row.id))).go();
        }
      }

      await (db.delete(db.products)..where((t) => t.ref.equals(dropRef))).go();
      return (await productByRef(keepRef))!;
    });
  }

  // ---------------------------------------------------------------------------
  // Verdicts (always written as the current profile)
  // ---------------------------------------------------------------------------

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

  Future<String> _resolveGroupId(Space space, String? groupId) async {
    if (space == Space.personal) {
      return '';
    }
    if (groupId != null && groupId.isNotEmpty) {
      return groupId;
    }
    final GroupManifest? manifest = await readManifest();
    if (manifest == null) {
      throw StateError('No group yet');
    }
    return manifest.groupId;
  }

  /// One tap writes the verdict offline. Removes the product from "На пробу".
  Future<Verdict> putVerdict({
    required String productRef,
    required Space space,
    required VerdictValue value,
    int? stars,
    String? note,
    String? groupId,
  }) async {
    if (stars != null && (stars < 1 || stars > 5)) {
      throw ArgumentError.value(stars, 'stars', 'must be 1..5');
    }
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final String gid = await _resolveGroupId(space, groupId);
      if (space == Space.group) {
        await _ensureCanWriteGroup(me, gid);
      }
      final VerdictRow? prev = await _verdictRow(me.id, productRef, space, gid);
      final DateTime now = _now();
      final Verdict next = Verdict(
        authorId: me.id,
        productRef: productRef,
        space: space,
        value: value,
        stars: stars,
        note: note,
        updatedAt: now,
        version: (prev?.version ?? 0) + 1,
        deleted: false,
      );
      await db.into(db.verdicts).insertOnConflictUpdate(_verdictCompanion(next, groupId: gid));

      // A verdict removes the product from the try queue (S4).
      await (db.update(db.tryItems)
            ..where(
              (t) => t.productRef.equals(productRef) & t.status.equalsValue(TryStatus.pending),
            ))
          .write(const TryItemsCompanion(status: Value<TryStatus>(TryStatus.done)));
      return next;
    });
  }

  /// Tombstone (D3): the row stays with `deleted = true` and a higher version.
  Future<void> deleteVerdict({
    required String productRef,
    required Space space,
    String? groupId,
  }) async {
    await db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final String gid = await _resolveGroupId(space, groupId);
      if (space == Space.group) {
        await _ensureCanWriteGroup(me, gid);
      }
      final VerdictRow? prev = await _verdictRow(me.id, productRef, space, gid);
      if (prev == null || prev.deleted) {
        return;
      }
      await (db.update(db.verdicts)..where(
            (t) =>
                t.authorId.equals(me.id) &
                t.productRef.equals(productRef) &
                t.space.equalsValue(space) &
                t.groupId.equals(gid),
          ))
          .write(
            VerdictsCompanion(
              deleted: const Value<bool>(true),
              version: Value<int>(prev.version + 1),
              updatedAt: Value<DateTime>(_now()),
            ),
          );
    });
  }

  /// Lock (D2): copies my group verdict into "Личное" and leaves a tombstone
  /// in the group. Returns false when there is no active group verdict to lock.
  Future<bool> lockVerdictToPersonal({required String productRef, String? groupId}) async {
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final GroupManifest? manifest = await readManifest(groupId: groupId);
      if (manifest == null) {
        return false;
      }
      final String gid = manifest.groupId;
      await _ensureCanWriteGroup(me, gid);
      final VerdictRow? group = await _verdictRow(me.id, productRef, Space.group, gid);
      if (group == null || group.deleted) {
        return false;
      }
      final DateTime now = _now();
      final VerdictRow? personalPrev = await _verdictRow(me.id, productRef, Space.personal);
      final Verdict personal = Verdict(
        authorId: me.id,
        productRef: productRef,
        space: Space.personal,
        value: group.value,
        stars: group.stars,
        note: group.note,
        updatedAt: now,
        version: (personalPrev?.version ?? 0) + 1,
      );
      await db.into(db.verdicts).insertOnConflictUpdate(_verdictCompanion(personal));
      await (db.update(db.verdicts)..where(
            (t) =>
                t.authorId.equals(me.id) &
                t.productRef.equals(productRef) &
                t.space.equalsValue(Space.group) &
                t.groupId.equals(gid),
          ))
          .write(
            VerdictsCompanion(
              deleted: const Value<bool>(true),
              version: Value<int>(group.version + 1),
              updatedAt: Value<DateTime>(now),
            ),
          );
      await setSetting(SettingKeys.lockWarned, '1');
      return true;
    });
  }

  // ---------------------------------------------------------------------------
  // Try queue ("На пробу")
  // ---------------------------------------------------------------------------

  Future<void> addTryItem(String productRef) async {
    final TryRow? existing =
        await (db.select(db.tryItems)..where((t) => t.productRef.equals(productRef))).getSingleOrNull();
    if (existing != null && existing.status == TryStatus.pending) {
      return;
    }
    await db.into(db.tryItems).insertOnConflictUpdate(
      TryItemsCompanion.insert(
        productRef: productRef,
        addedAt: existing?.addedAt.toUtc() ?? _now(),
        status: TryStatus.pending,
      ),
    );
  }

  /// Swipe "убрать": the product leaves the queue without a verdict.
  Future<void> removeTryItem(String productRef) async {
    await (db.delete(db.tryItems)..where((t) => t.productRef.equals(productRef))).go();
  }

  // ---------------------------------------------------------------------------
  // Export bundles (pure read; never mutates)
  // ---------------------------------------------------------------------------

  Future<ExportBundle> buildGroupExportBundle({String? groupId}) async {
    final GroupManifest? manifest = await readManifest(groupId: groupId);
    if (manifest == null) {
      throw StateError('No group yet');
    }
    final List<VerdictRow> rows = await (db.select(db.verdicts)
          ..where(
            (t) =>
                t.space.equalsValue(Space.group) & t.groupId.equals(manifest.groupId),
          ))
        .get();
    final List<Verdict> verdicts = rows.map(_verdict).toList();
    final Set<String> refs = verdicts.map((Verdict v) => v.productRef).toSet();
    final List<Product> products =
        (await db.select(db.products).get()).map(_product).where((Product p) => refs.contains(p.ref)).toList();
    final List<CodeRow> aliasRows = await db.select(db.productCodes).get();
    final List<CodeAlias> aliases =
        aliasRows.map(_alias).where((CodeAlias a) => refs.contains(a.productRef)).toList();

    // Invariant 2 (physical privacy): a group bundle is built ONLY from rows
    // with space == group. Personal verdicts are never even read here.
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
    );
    validateExportMap(bundle.toJson());
    return bundle;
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
    final List<VerdictRow> rows = await (db.select(db.verdicts)
          ..where(
            (t) =>
                t.space.equalsValue(Space.group) &
                t.authorId.equals(me.id) &
                t.groupId.equals(manifest.groupId),
          ))
        .get();
    final List<Verdict> verdicts = rows.map(_verdict).toList();
    final Set<String> refs = verdicts.map((Verdict v) => v.productRef).toSet();
    final List<Product> products =
        (await db.select(db.products).get()).map(_product).where((Product p) => refs.contains(p.ref)).toList();
    final List<CodeRow> aliasRows = await db.select(db.productCodes).get();
    final List<CodeAlias> aliases =
        aliasRows.map(_alias).where((CodeAlias a) => refs.contains(a.productRef)).toList();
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
    );
    validateExportMap(bundle.toJson());
    return bundle;
  }

  Future<ExportBundle> buildPersonalBackupBundle() async {
    final List<VerdictRow> rows = await (db.select(db.verdicts)
          ..where((t) => t.space.equalsValue(Space.personal)))
        .get();
    final List<Verdict> verdicts = rows.map(_verdict).toList();
    final Set<String> refs = verdicts.map((Verdict v) => v.productRef).toSet();
    final List<Product> products =
        (await db.select(db.products).get()).map(_product).where((Product p) => refs.contains(p.ref)).toList();
    final List<CodeAlias> aliases =
        (await db.select(db.productCodes).get()).map(_alias).where((CodeAlias a) => refs.contains(a.productRef)).toList();
    final Set<String> verdictAuthors = verdicts.map((Verdict v) => v.authorId).toSet();
    final Map<String, AuthorProfile> authors = <String, AuthorProfile>{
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
      authors: authors.values.toList(),
      products: products,
      aliases: aliases,
      verdicts: verdicts,
    );
    validateExportMap(bundle.toJson());
    return bundle;
  }

  // ---------------------------------------------------------------------------
  // Import: preview (dry run) and atomic merge
  // ---------------------------------------------------------------------------

  Future<ImportPreview> previewImportSource(String source) async =>
      previewImportBundle(decodeExportBundle(source));

  String _bundleVerdictKey(Verdict v, String groupId) =>
      '${verdictKey(v.authorId, v.productRef, v.space)}|$groupId';

  Future<ImportPreview> previewImportBundle(ExportBundle bundle) async {
    final List<Product> localProducts = (await db.select(db.products).get()).map(_product).toList();
    final Map<String, Product> productsByRef = <String, Product>{
      for (final Product p in localProducts) p.ref: p,
    };
    final GroupManifest? localManifest = await readManifest();
    final bool hasManifest = bundle.manifest != null;
    final bool createsGroup = hasManifest && localManifest == null;
    final bool mergesForeignGroup =
        hasManifest && localManifest != null && localManifest.groupId != bundle.manifest!.groupId;
    final String targetGroupId = hasManifest
        ? (localManifest?.groupId ?? bundle.manifest!.groupId)
        : '';
    final Map<String, Verdict> verdictsByKey = <String, Verdict>{
      for (final VerdictRow r in await db.select(db.verdicts).get())
        _bundleVerdictKey(_verdict(r), r.groupId): _verdict(r),
    };
    final Map<String, CodeRow> localAliases = <String, CodeRow>{
      for (final CodeRow a in await db.select(db.productCodes).get()) a.code: a,
    };
    final Set<String> localAuthors = (await db.select(db.knownAuthors).get()).map((AuthorRow a) => a.id).toSet();

    int newProducts = 0, updatedProducts = 0;
    for (final Product incoming in bundle.products) {
      final Product? existing = productsByRef[incoming.ref];
      if (existing == null) {
        newProducts++;
      } else if (mergeProduct(existing, incoming) != existing) {
        updatedProducts++;
      }
    }

    int newVerdicts = 0, updatedVerdicts = 0, unchanged = 0;
    for (final Verdict incoming in bundle.verdicts) {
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
    for (final AuthorProfile a in bundle.authors) {
      if (!localAuthors.contains(a.id)) {
        newAuthors++;
      }
    }

    int changedAliases = 0;
    for (final CodeAlias a in bundle.aliases) {
      final CodeRow? existing = localAliases[a.code];
      if (existing == null || existing.productRef != a.productRef || existing.kind != a.kind) {
        changedAliases++;
      }
    }

    return ImportPreview(
      bundle: bundle,
      newProducts: newProducts,
      updatedProducts: updatedProducts,
      newVerdicts: newVerdicts,
      updatedVerdicts: updatedVerdicts,
      unchangedVerdicts: unchanged,
      newAuthors: newAuthors,
      changedAliases: changedAliases,
      createsGroup: createsGroup,
      mergesForeignGroup: mergesForeignGroup,
    );
  }

  Future<ImportResult> importFromSource(String source) async =>
      importBundle(decodeExportBundle(source));

  /// Applies the whole bundle in ONE transaction. Any failure rolls everything
  /// back — there is no partial import (invariant 5, test 16).
  Future<ImportResult> importBundle(
    ExportBundle bundle, {
    Map<String, Uint8List> photos = const <String, Uint8List>{},
  }) async {
    // Re-validate even if the caller already decoded the bundle.
    validateExportMap(bundle.toJson());
    if (photos.isNotEmpty) {
      await _ensureDocsDir();
    }

    return db.transaction(() async {
      final DateTime now = _now();
      final AuthorProfile me = await _requireProfile();

      // --- Products ---------------------------------------------------------
      final Map<String, Product> existingProducts = <String, Product>{
        for (final ProductRow r in await db.select(db.products).get()) r.ref: _product(r),
      };
      int productsAdded = 0, productsUpdated = 0;
      for (final Product incoming in bundle.products) {
        final Product? existing = existingProducts[incoming.ref];
        if (existing == null) {
          await db.into(db.products).insert(_productCompanion(incoming));
          existingProducts[incoming.ref] = incoming;
          productsAdded++;
        } else {
          final Product merged = mergeProduct(existing, incoming);
          if (merged != existing) {
            await db.into(db.products).insertOnConflictUpdate(_productCompanion(merged));
            existingProducts[incoming.ref] = merged;
            productsUpdated++;
          }
        }
      }

      // --- Photos (content-addressed files, ADR-026) -------------------------
      // Only products whose winning photoHash matches the supplied bytes get a
      // local photoPath; files are stored once as docs/photos/<hash>.<ext>.
      if (photos.isNotEmpty) {
        final Map<String, String> storedByHash = <String, String>{};
        for (final Product incoming in bundle.products) {
          final String? hash = incoming.photoHash;
          if (hash == null || !photos.containsKey(hash)) {
            continue;
          }
          final Product? current = existingProducts[incoming.ref];
          if (current == null || current.photoHash != hash) {
            continue;
          }
          final String localPath = storedByHash[hash] ??= _storePhotoBytes(hash, photos[hash]!);
          if (current.photoPath != localPath) {
            final Product withPhoto = current.copyWith(photoPath: localPath);
            await db.into(db.products).insertOnConflictUpdate(_productCompanion(withPhoto));
            existingProducts[incoming.ref] = withPhoto;
          }
        }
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
          final String ref = existing.productRef.compareTo(incoming.productRef) <= 0
              ? existing.productRef
              : incoming.productRef;
          final CodeKind kind = existing.kind == CodeKind.weight || incoming.kind == CodeKind.weight
              ? CodeKind.weight
              : CodeKind.extra;
          // Compare moments, not DateTime objects: drift reads local DateTimes
          // while bundle JSON parses as UTC, so `==` would see a phantom change
          // on every import.
          final DateTime createdAt = incoming.createdAt.isBefore(existing.createdAt)
              ? incoming.createdAt
              : existing.createdAt;
          if (ref != existing.productRef ||
              kind != existing.kind ||
              !createdAt.isAtSameMomentAs(existing.createdAt)) {
            await _upsertAlias(CodeAlias(code: incoming.code, productRef: ref, kind: kind, createdAt: createdAt));
            aliasesChanged++;
          }
        }
      }

      // --- Authors ----------------------------------------------------------
      final Map<String, AuthorRow> existingAuthors = <String, AuthorRow>{
        for (final AuthorRow r in await db.select(db.knownAuthors).get()) r.id: r,
      };
      final Set<String> bundleAuthorIds = bundle.authors.map((AuthorProfile a) => a.id).toSet();
      final Set<String> freshAuthorIds = <String>{
        for (final AuthorProfile a in bundle.authors)
          if (a.id != me.id) a.id,
      };
      int authorsAdded = 0;
      for (final AuthorProfile incoming in bundle.authors) {
        final AuthorRow? existing = existingAuthors[incoming.id];
        if (existing == null) {
          await db.into(db.knownAuthors).insert(
            KnownAuthorsCompanion.insert(
              id: incoming.id,
              name: incoming.name,
              emoji: Value<String>(incoming.emoji),
              avatar: Value<String?>(incoming.avatar),
              lastReceivedAt: Value<DateTime?>(incoming.id == me.id ? null : now),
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
              lastReceivedAt: Value<DateTime?>(now),
              updatedAt: Value<DateTime>(now),
            ),
          );
        }
      }
      // --- Manifest (same group or "gift" merged into the active group) ------
      bool groupCreated = false, groupMerged = false;
      final GroupManifest? incomingManifest = bundle.manifest;
      String targetGroupId = '';
      if (incomingManifest != null) {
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
          meId: me.id,
          meName: me.name,
          meEmoji: me.emoji,
          meAvatar: me.avatar,
        );
        targetGroupId = merged.groupId;
        if (base == null) {
          groupCreated = true;
        } else if (jsonEncode(base.toJson()) != jsonEncode(merged.toJson())) {
          groupMerged = true;
        }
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
          if (member.id != me.id) {
            freshAuthorIds.add(member.id);
          }
          if (!existingAuthors.containsKey(member.id) && member.id != me.id) {
            await db.into(db.knownAuthors).insertOnConflictUpdate(
              KnownAuthorsCompanion.insert(
                id: member.id,
                name: member.name,
                emoji: Value<String>(member.emoji),
                avatar: Value<String?>(member.avatar),
                lastReceivedAt: Value<DateTime?>(member.id == me.id ? null : now),
                updatedAt: now,
              ),
            );
            existingAuthors[member.id] = AuthorRow(
              id: member.id,
              name: member.name,
              emoji: member.emoji,
              avatar: member.avatar,
              lastReceivedAt: member.id == me.id ? null : now,
              updatedAt: now,
            );
            if (!bundleAuthorIds.contains(member.id)) {
              authorsAdded++;
            }
          }
        }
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

      // --- Verdicts ---------------------------------------------------------
      final Map<String, Verdict> existingVerdicts = <String, Verdict>{
        for (final VerdictRow r in await db.select(db.verdicts).get())
          _bundleVerdictKey(_verdict(r), r.groupId): _verdict(r),
      };
      int verdictsAdded = 0, verdictsUpdated = 0;
      for (final Verdict incoming in bundle.verdicts) {
        final String gid = incoming.space == Space.personal ? '' : targetGroupId;
        final String key = _bundleVerdictKey(incoming, gid);
        final Verdict? existing = existingVerdicts[key];
        final Verdict winner = mergeVerdict(existing, incoming)!;
        if (existing == null) {
          await db.into(db.verdicts).insert(_verdictCompanion(winner, groupId: gid));
          verdictsAdded++;
        } else if (winner != existing) {
          await db.into(db.verdicts).insertOnConflictUpdate(
            _verdictCompanion(winner, groupId: gid),
          );
          verdictsUpdated++;
        }
        existingVerdicts[key] = winner;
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
      );
    });
  }

  /// Convenience used by tests and debug tools: current local state as a
  /// bundle of the given kind (validates invariants).
  /// S6.7/ADR-031: shares one product card into another group.
  ///
  /// Only the product metadata already in the global catalog and MY active
  /// verdict from [sourceSpace]/[sourceGroupId] are copied. Foreign authors'
  /// verdicts are never copied (privacy between groups). The target group gets
  /// a new version of my verdict with the same value/stars/note.
  Future<Verdict> transferProductToGroup({
    required String productRef,
    required String targetGroupId,
    required Space sourceSpace,
    String? sourceGroupId,
  }) async {
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final GroupManifest? target = await readManifest(groupId: targetGroupId);
      if (target == null) {
        throw ArgumentError.value(targetGroupId, 'targetGroupId', 'unknown group');
      }
      await _ensureCanWriteGroup(me, targetGroupId);
      final String sourceGid = sourceSpace == Space.personal
          ? ''
          : (sourceGroupId ?? (await readManifest())?.groupId ?? '');
      if (sourceSpace == Space.group && sourceGid == targetGroupId) {
        throw ArgumentError('Source and target groups are the same');
      }
      final VerdictRow? source = await _verdictRow(me.id, productRef, sourceSpace, sourceGid);
      if (source == null || source.deleted) {
        throw StateError('No active verdict to share');
      }
      final VerdictRow? prev = await _verdictRow(me.id, productRef, Space.group, targetGroupId);
      final DateTime now = _now();
      final Verdict next = Verdict(
        authorId: me.id,
        productRef: productRef,
        space: Space.group,
        value: source.value,
        stars: source.stars,
        note: source.note,
        updatedAt: now,
        version: (prev?.version ?? 0) + 1,
        deleted: false,
      );
      await db.into(db.verdicts).insertOnConflictUpdate(
        _verdictCompanion(next, groupId: targetGroupId),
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

  // ---------------------------------------------------------------------------
  // Shopping lists (S9 / ADR-035; personal lists are device-local)
  // ---------------------------------------------------------------------------

  String? _cleanOptional(String? value) {
    final String? clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }

  Stream<List<ShoppingList>> watchShoppingLists({
    Space space = Space.personal,
    String? groupId,
  }) {
    return db.select(db.shoppingLists).watch().map((List<ShoppingListRow> rows) {
      final List<ShoppingList> lists = <ShoppingList>[];
      for (final ShoppingListRow row in rows) {
        if (row.space != space) {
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
    });
  }

  Stream<List<ShoppingItem>> watchShoppingItems({String? listId}) {
    final Selectable<ShoppingItemRow> query = listId == null
        ? db.select(db.shoppingListItems)
        : (db.select(db.shoppingListItems)..where((t) => t.listId.equals(listId)));
    return query.watch().map((List<ShoppingItemRow> rows) {
      final List<ShoppingItem> items = rows.map(_shoppingItem).toList();
      items.sort((ShoppingItem a, ShoppingItem b) {
        final int byOrder = a.sortOrder.compareTo(b.sortOrder);
        if (byOrder != 0) {
          return byOrder;
        }
        final int byDate = a.createdAt.compareTo(b.createdAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });
      return items;
    });
  }

  Future<ShoppingList?> shoppingListById(String id) async {
    final ShoppingListRow? row =
        await (db.select(db.shoppingLists)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _shoppingList(row);
  }

  Future<ShoppingItem?> shoppingItemById(String id) async {
    final ShoppingItemRow? row =
        await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _shoppingItem(row);
  }

  Future<List<ShoppingItem>> shoppingItemsForList(String listId) async {
    final List<ShoppingItemRow> rows =
        await (db.select(db.shoppingListItems)..where((t) => t.listId.equals(listId))).get();
    final List<ShoppingItem> items = rows.map(_shoppingItem).toList();
    items.sort((ShoppingItem a, ShoppingItem b) {
      final int byOrder = a.sortOrder.compareTo(b.sortOrder);
      if (byOrder != 0) {
        return byOrder;
      }
      final int byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
    return items;
  }

  Future<ShoppingItem?> shoppingItemForProduct(String listId, String productRef) async {
    final ShoppingItemRow? row = await (db.select(db.shoppingListItems)
          ..where((t) => t.listId.equals(listId) & t.productRef.equals(productRef)))
        .getSingleOrNull();
    return row == null ? null : _shoppingItem(row);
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
      final DateTime now = _now();
      await (db.update(db.shoppingLists)..where((t) => t.id.equals(id))).write(
        ShoppingListsCompanion(
          name: Value<String>(clean),
          updatedAt: Value<DateTime>(now),
        ),
      );
      return existing.copyWith(name: clean, updatedAt: now);
    });
  }

  Future<void> deleteShoppingList(String id) async {
    await db.transaction(() async {
      await (db.delete(db.shoppingLists)..where((t) => t.id.equals(id))).go();
      final String? active = await getSetting(SettingKeys.activeShoppingListId);
      if (active == id) {
        await setSetting(SettingKeys.activeShoppingListId, '');
      }
    });
  }

  Future<void> _resetShoppingProgressRows(String listId) async {
    await (db.update(db.shoppingListItems)..where((t) => t.listId.equals(listId)))
        .write(const ShoppingListItemsCompanion(takenQty: Value<int>(0)));
  }

  /// Starts a fresh shopping trip on [listId]: local taken progress is reset
  /// (the list is reusable) and the list becomes the active shopping list.
  Future<void> startShoppingList(String listId) async {
    await db.transaction(() async {
      final ShoppingList? list = await shoppingListById(listId);
      if (list == null) {
        throw ArgumentError.value(listId, 'listId', 'unknown shopping list');
      }
      await _resetShoppingProgressRows(listId);
      await setSetting(SettingKeys.activeShoppingListId, listId);
    });
  }

  /// Finishes shopping: clears the active session and resets local taken
  /// progress so the same list can be reused next time.
  Future<void> finishShoppingList(String listId) async {
    await db.transaction(() async {
      await _resetShoppingProgressRows(listId);
      final String? active = await getSetting(SettingKeys.activeShoppingListId);
      if (active == listId) {
        await setSetting(SettingKeys.activeShoppingListId, '');
      }
    });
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
      final Product? product = await productByRef(productRef);
      if (product == null) {
        throw ArgumentError.value(productRef, 'productRef', 'unknown product');
      }
      final DateTime now = _now();
      final ShoppingItemRow? existing = await (db.select(db.shoppingListItems)
            ..where((t) => t.listId.equals(listId) & t.productRef.equals(productRef)))
          .getSingleOrNull();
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
      if (row == null) {
        throw ArgumentError.value(id, 'id', 'unknown shopping item');
      }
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
    if (row == null) {
      throw ArgumentError.value(id, 'id', 'unknown shopping item');
    }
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

  Future<void> removeShoppingItem(String id) async {
    await db.transaction(() async {
      final ShoppingItemRow? row =
          await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null) {
        return;
      }
      await (db.delete(db.shoppingListItems)..where((t) => t.id.equals(id))).go();
      await _touchShoppingList(row.listId, _now());
    });
  }

  Future<ExportBundle> exportBundle(ExportKind kind) =>
      kind == ExportKind.group ? buildGroupExportBundle() : buildPersonalBackupBundle();
}
