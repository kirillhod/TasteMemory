import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// Maximum accepted avatar data URI length (a 256 px WebP/JPEG plus base64
/// overhead). Protects import, storage and UI decoding from oversized avatars.
const int kMaxAvatarDataUriLength = 256 * 1024;

/// Whether [avatar] is absent (`null`/empty) or a valid bounded base64 image
/// data URI (`data:image/...;base64,...`).
bool isValidAvatarDataUri(String? avatar) {
  if (avatar == null || avatar.isEmpty) {
    return true;
  }
  if (avatar.length > kMaxAvatarDataUriLength) {
    return false;
  }
  final int comma = avatar.indexOf(',');
  if (!avatar.startsWith('data:image/') ||
      comma <= 0 ||
      comma == avatar.length - 1) {
    return false;
  }
  if (!avatar.substring(0, comma).endsWith(';base64')) {
    return false;
  }
  try {
    base64Decode(avatar.substring(comma + 1));
    return true;
  } on Object {
    return false;
  }
}

/// Version of every open-JSON file / entity schema (SPEC §3, invariant 5).
const int kSchemaVersion = 1;

/// Marker of TasteMemory export bundles (files, "подарок базы").
const String kExportFormat = 'tastememory.export';

@JsonEnum()
enum VerdictValue {
  @JsonValue('buy')
  buy,
  @JsonValue('neutral')
  neutral,
  @JsonValue('never')
  never,
}

@JsonEnum()
enum Space {
  @JsonValue('personal')
  personal,
  @JsonValue('group')
  group,
}

@JsonEnum()
enum ProductSource {
  @JsonValue('off')
  off,
  @JsonValue('manual')
  manual,
}

@JsonEnum()
enum MemberRole {
  @JsonValue('owner')
  owner,
  @JsonValue('editor')
  editor,
  @JsonValue('viewer')
  viewer,
}

@JsonEnum()
enum TryStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('done')
  done,
  @JsonValue('removed')
  removed,
}

@JsonEnum()
enum CodeKind {
  @JsonValue('weight')
  weight,
  @JsonValue('extra')
  extra,
}

@JsonEnum()
enum ExportKind {
  /// Group data: group-space verdicts of all authors, never personal ones.
  @JsonValue('group')
  group,

  /// Explicit personal backup ("бэкап личного"): personal-space verdicts only.
  @JsonValue('personal_backup')
  personalBackup,
}

/// A catalog product.
///
/// The product key (`ref`) is a normalized GTIN-14 when [gtin] is set,
/// otherwise the manual product's [localId] UUID (SPEC §2, invariant 4).
@freezed
abstract class Product with _$Product {
  const Product._();

  const factory Product({
    @JsonKey(name: 'local_id') required String localId,
    String? gtin,
    required String name,
    String? brand,
    @JsonKey(name: 'photo_path') String? photoPath,

    /// SHA-256 (lowercase hex) of the local photo bytes; the photo file is
    /// addressed by this hash in sync folders/ZIP archives (ADR-026).
    @JsonKey(name: 'photo_hash') String? photoHash,
    @JsonKey(name: 'image_url') String? imageUrl,

    /// Optional Open Food Facts details (filled asynchronously when online;
    /// never edited by hand, synced with the product metadata).
    String? ingredients,
    String? allergens,
    String? quantity,
    String? categories,
    String? manufacturer,
    String? origin,
    required ProductSource source,

    /// True once the user edited the product card by hand: OFF enrichment must
    /// never overwrite or refill its fields, and merge treats the edited record
    /// as authoritative (ADR-041).
    @JsonKey(name: 'user_edited') @Default(false) bool userEdited,
    @JsonKey(name: 'schema_version') @Default(kSchemaVersion) int schemaVersion,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

  /// Product key: GTIN-14 for barcoded goods, UUID for manual goods.
  String get ref => gtin ?? localId;
}

/// One author's opinion about one product in one space.
///
/// Deletion is a tombstone: [deleted] == true with a higher [version] and the
/// row is kept forever (invariant 3). Versions are monotonic per author, so
/// merging never needs cross-author last-write-wins (invariant 7).
@freezed
abstract class Verdict with _$Verdict {
  const factory Verdict({
    @JsonKey(name: 'author_id') required String authorId,
    @JsonKey(name: 'product_ref') required String productRef,
    required Space space,
    required VerdictValue value,
    int? stars,
    String? note,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
    @Default(false) bool deleted,
    @JsonKey(name: 'schema_version') @Default(kSchemaVersion) int schemaVersion,
  }) = _Verdict;

  factory Verdict.fromJson(Map<String, dynamic> json) => _$VerdictFromJson(json);
}

/// Stable key of a verdict: one author writes one verdict per product & space.
String verdictKey(String authorId, String productRef, Space space) =>
    '$authorId|$productRef|${space.name}';

/// Public author profile (never contains secrets).
@freezed
abstract class AuthorProfile with _$AuthorProfile {
  const factory AuthorProfile({
    required String id,
    required String name,
    @Default('🙂') String emoji,

    /// Optional custom avatar: a small JPEG as a data URI (base64), so it is
    /// self-contained in open JSON exports/manifests.
    String? avatar,
    @JsonKey(name: 'schema_version') @Default(kSchemaVersion) int schemaVersion,

    /// Local-only: when data from this author last arrived in the active group
    /// (injected from GroupFreshness by the UI provider). Drives the "> 24 h"
    /// freshness line; never written to files.
    @JsonKey(includeFromJson: false, includeToJson: false)
    DateTime? lastReceivedAt,
  }) = _AuthorProfile;

  factory AuthorProfile.fromJson(Map<String, dynamic> json) =>
      _$AuthorProfileFromJson(json);
}

/// Member of a family group, as stored in the group manifest.
@freezed
abstract class GroupMember with _$GroupMember {
  const factory GroupMember({
    required String id,
    required String name,
    @Default('🙂') String emoji,

    /// Optional custom avatar (small JPEG data URI), shared via the manifest.
    String? avatar,
    required MemberRole role,
    @JsonKey(name: 'joined_at') required DateTime joinedAt,
    @JsonKey(name: 'left_at') DateTime? leftAt,

    /// Local soft-action timestamp for deterministic role change sync.
    @JsonKey(name: 'role_updated_at') DateTime? roleUpdatedAt,

    /// Local soft-action timestamp for deterministic leave/rejoin sync
    /// (absent in older manifests; legacy left records fall back to [leftAt]).
    @JsonKey(name: 'membership_updated_at') DateTime? membershipUpdatedAt,

    /// Soft-removal timestamp set by the active group owner (ADR-080). A
    /// removed member is hidden from the participant list; their group verdicts
    /// are deleted and stale copies cannot resurrect them.
    @JsonKey(name: 'removed_at') DateTime? removedAt,

    /// When this member's own name/emoji/avatar last changed, for deterministic
    /// profile-field sync between devices (absent in older manifests). Ties or
    /// missing timestamps fall back to a commutative canonical-value order.
    @JsonKey(name: 'profile_updated_at') DateTime? profileUpdatedAt,
  }) = _GroupMember;

  factory GroupMember.fromJson(Map<String, dynamic> json) =>
      _$GroupMemberFromJson(json);
}

/// Default emoji fallback for a group without a custom avatar photo.
const String kDefaultGroupEmoji = '👥';

/// Group manifest: the single "Семья" group (SPEC §2, §3).
@freezed
abstract class GroupManifest with _$GroupManifest {
  const factory GroupManifest({
    @JsonKey(name: 'group_id') required String groupId,
    required String name,
    required String key,

    /// Group emoji shown as the fallback group avatar (same scheme as a user
    /// profile: optional custom photo [avatar], emoji fallback).
    @Default(kDefaultGroupEmoji) String emoji,

    /// Optional custom group avatar (small JPEG/WebP data URI), shared via the
    /// manifest and exported like member avatars.
    String? avatar,
    required List<GroupMember> members,

    /// When the group name was last changed (for deterministic name sync
    /// between devices of the same group; absent in older files).
    @JsonKey(name: 'name_updated_at') DateTime? nameUpdatedAt,

    /// When the group emoji/avatar was last changed (independent deterministic
    /// profile sync between devices of the same group).
    @JsonKey(name: 'profile_updated_at') DateTime? profileUpdatedAt,
    @JsonKey(name: 'schema_version') @Default(kSchemaVersion) int schemaVersion,
  }) = _GroupManifest;

  factory GroupManifest.fromJson(Map<String, dynamic> json) =>
      _$GroupManifestFromJson(json);
}

extension GroupManifestX on GroupManifest {
  GroupMember? memberById(String id) {
    for (final GroupMember member in members) {
      if (member.id == id) {
        return member;
      }
    }
    return null;
  }

  /// Members still shown in the participant UI (left members keep their
  /// "left" badge; owner-removed tombstones are hidden).
  List<GroupMember> get visibleMembers =>
      members.where((GroupMember m) => m.removedAt == null).toList(growable: false);

  int get visibleMemberCount => members.where((GroupMember m) => m.removedAt == null).length;
}

/// Whether [me] may write group data in [manifest]: an active member with the
/// editor or owner role (viewer, left and removed members are read-only).
bool canWriteGroupData(GroupManifest? manifest, AuthorProfile? me) {
  if (manifest == null || me == null) {
    return false;
  }
  final GroupMember? member = manifest.memberById(me.id);
  return member != null &&
      member.leftAt == null &&
      member.removedAt == null &&
      member.role != MemberRole.viewer;
}

/// Entry of the local "На пробу" queue (device-only, never exported).
class TryEntry {
  const TryEntry({
    required this.productRef,
    required this.addedAt,
    required this.status,
  });

  final String productRef;
  final DateTime addedAt;
  final TryStatus status;
}

/// Binding of an auxiliary barcode to a product: weighted codes (prefix 2)
/// and extra codes, so the same product resolves from several codes (D5, §2).
@freezed
abstract class CodeAlias with _$CodeAlias {
  const factory CodeAlias({
    required String code,
    @JsonKey(name: 'product_ref') required String productRef,
    required CodeKind kind,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'schema_version') @Default(kSchemaVersion) int schemaVersion,
  }) = _CodeAlias;

  factory CodeAlias.fromJson(Map<String, dynamic> json) =>
      _$CodeAliasFromJson(json);
}

/// A shopping list (S9/ADR-035). Personal lists have `space == personal` and
/// empty `groupId` and never leave the device; group lists belong to one group
/// and sync through group bundles (ADR-040). Group deletion is a tombstone:
/// [deleted] == true with a higher [version].
@freezed
abstract class ShoppingList with _$ShoppingList {
  const factory ShoppingList({
    required String id,
    required String name,
    @Default(Space.personal) Space space,
    @JsonKey(name: 'group_id') @Default('') String groupId,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @Default(1) int version,
    @Default(false) bool deleted,
    @JsonKey(name: 'schema_version') @Default(kSchemaVersion) int schemaVersion,
  }) = _ShoppingList;

  factory ShoppingList.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListFromJson(json);
}

/// One line of a shopping list: a catalog product (barcoded or manual product
/// without a barcode) with the quantity to buy. [takenQty] is local-only
/// shopping progress and is never exported/synced (ADR-035).
@freezed
abstract class ShoppingItem with _$ShoppingItem {
  const ShoppingItem._();

  const factory ShoppingItem({
    required String id,
    @JsonKey(name: 'list_id') required String listId,
    @JsonKey(name: 'product_ref') required String productRef,
    @JsonKey(name: 'qty_needed') @Default(1) int qtyNeeded,
    String? unit,
    @JsonKey(name: 'assignee_id') String? assigneeId,
    String? note,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
    @JsonKey(includeFromJson: false, includeToJson: false) @Default(0) int takenQty,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @Default(1) int version,
    @Default(false) bool deleted,
    @JsonKey(name: 'schema_version') @Default(kSchemaVersion) int schemaVersion,
  }) = _ShoppingItem;

  factory ShoppingItem.fromJson(Map<String, dynamic> json) =>
      _$ShoppingItemFromJson(json);

  int get remaining => qtyNeeded > takenQty ? qtyNeeded - takenQty : 0;
  bool get isTaken => qtyNeeded > 0 && takenQty >= qtyNeeded;
}

/// Self-contained JSON bundle for "подарок базы" (export / import, S6.8).
///
/// [ExportKind.group] bundles never contain personal-space verdicts or products
/// that exist only in the personal space (invariant 2).
@freezed
abstract class ExportBundle with _$ExportBundle {
  const factory ExportBundle({
    @Default(kExportFormat) String format,
    @JsonKey(name: 'schema_version') @Default(kSchemaVersion) int schemaVersion,
    @JsonKey(name: 'exported_at') required DateTime exportedAt,
    @JsonKey(name: 'export_kind') required ExportKind exportKind,
    GroupManifest? manifest,

    /// Saved owner profile of a personal backup (ADR-048): the identity that
    /// is adopted when the backup is restored on a new device. Absent in older
    /// personal backups and in group exports.
    AuthorProfile? profile,
    @Default(<AuthorProfile>[]) List<AuthorProfile> authors,
    @Default(<Product>[]) List<Product> products,
    @Default(<CodeAlias>[]) List<CodeAlias> aliases,
    @Default(<Verdict>[]) List<Verdict> verdicts,

    /// Group shopping lists and their lines (ADR-040). Personal lists are
    /// never exported; `takenQty` is local-only and never serialized.
    @JsonKey(name: 'shopping_lists')
    @Default(<ShoppingList>[]) List<ShoppingList> shoppingLists,
    @JsonKey(name: 'shopping_items')
    @Default(<ShoppingItem>[]) List<ShoppingItem> shoppingItems,
  }) = _ExportBundle;

  factory ExportBundle.fromJson(Map<String, dynamic> json) =>
      _$ExportBundleFromJson(json);
}
