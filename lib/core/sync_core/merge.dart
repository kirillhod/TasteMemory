import '../models/models.dart';
import 'export_format.dart' show canonicalJson;

/// Merge rules of the sync-agnostic core (SPEC §3, invariants 3, 6, 7).
///
/// Everything here is pure and deterministic:
/// * a verdict is identified by (author, product, space);
/// * versions are compared only WITHIN one author — there is no cross-author
///   last-write-wins;
/// * equal versions with different content (a hand-edited file) are resolved
///   by a total order on canonical JSON, so merging stays commutative and
///   idempotent: import(A, B) == import(B, A) == import(A, A, B).

/// Merges two versions of the same verdict. `null` means "absent".
///
/// Throws [ArgumentError] when the verdicts belong to different keys.
Verdict? mergeVerdict(Verdict? local, Verdict? incoming) {
  if (local == null) {
    return incoming;
  }
  if (incoming == null) {
    return local;
  }
  if (local.authorId != incoming.authorId ||
      local.productRef != incoming.productRef ||
      local.space != incoming.space) {
    throw ArgumentError('mergeVerdict called for different verdict keys');
  }
  if (local.version != incoming.version) {
    return incoming.version > local.version ? incoming : local;
  }
  final String a = canonicalJson(local.toJson());
  final String b = canonicalJson(incoming.toJson());
  return b.compareTo(a) > 0 ? incoming : local;
}

/// Merges any number of verdict collections into one map keyed by [verdictKey].
Map<String, Verdict> mergeVerdicts(Iterable<Verdict> local, Iterable<Verdict> incoming) {
  final Map<String, Verdict> result = <String, Verdict>{
    for (final Verdict verdict in local)
      verdictKey(verdict.authorId, verdict.productRef, verdict.space): verdict,
  };
  for (final Verdict verdict in incoming) {
    final String key = verdictKey(verdict.authorId, verdict.productRef, verdict.space);
    result[key] = mergeVerdict(result[key], verdict)!;
  }
  return result;
}

/// Logical key of a shopping-list line. `id` is only a local line key; across
/// devices the same planned product in one list is one line (ADR-040).
String shoppingItemKey(String listId, String productRef) => '$listId|$productRef';

/// Merges two versions of the same shopping list (same [ShoppingList.id]).
///
/// Higher [ShoppingList.version] wins; equal versions are resolved by a total
/// order on canonical JSON, so merging stays commutative and idempotent. A
/// deletion tombstone is an ordinary higher-version record.
ShoppingList? mergeShoppingList(ShoppingList? local, ShoppingList? incoming) {
  if (local == null) {
    return incoming;
  }
  if (incoming == null) {
    return local;
  }
  if (local.id != incoming.id) {
    throw ArgumentError('mergeShoppingList called for different list ids');
  }
  if (local.version != incoming.version) {
    return incoming.version > local.version ? incoming : local;
  }
  final String a = canonicalJson(local.toJson());
  final String b = canonicalJson(incoming.toJson());
  return b.compareTo(a) > 0 ? incoming : local;
}

/// Merges any number of shopping lists into one map keyed by list id.
Map<String, ShoppingList> mergeShoppingLists(
  Iterable<ShoppingList> local,
  Iterable<ShoppingList> incoming,
) {
  final Map<String, ShoppingList> result = <String, ShoppingList>{
    for (final ShoppingList list in local) list.id: list,
  };
  for (final ShoppingList list in incoming) {
    result[list.id] = mergeShoppingList(result[list.id], list)!;
  }
  return result;
}

/// Merges two versions of the same shopping-list line (same list and product).
///
/// Version wins, then canonical JSON (which never contains local `takenQty`).
/// The winner keeps its own `id`: concurrent adds of the same product on two
/// devices converge to one deterministic line record.
ShoppingItem? mergeShoppingItem(ShoppingItem? local, ShoppingItem? incoming) {
  if (local == null) {
    return incoming;
  }
  if (incoming == null) {
    return local;
  }
  if (local.listId != incoming.listId || local.productRef != incoming.productRef) {
    throw ArgumentError('mergeShoppingItem called for different line keys');
  }
  if (local.version != incoming.version) {
    return incoming.version > local.version ? incoming : local;
  }
  final String a = canonicalJson(local.toJson());
  final String b = canonicalJson(incoming.toJson());
  return b.compareTo(a) > 0 ? incoming : local;
}

/// Merges any number of shopping-list lines into one map keyed by
/// [shoppingItemKey] (list id + product ref).
Map<String, ShoppingItem> mergeShoppingItems(
  Iterable<ShoppingItem> local,
  Iterable<ShoppingItem> incoming,
) {
  final Map<String, ShoppingItem> result = <String, ShoppingItem>{
    for (final ShoppingItem item in local)
      shoppingItemKey(item.listId, item.productRef): item,
  };
  for (final ShoppingItem item in incoming) {
    final String key = shoppingItemKey(item.listId, item.productRef);
    result[key] = mergeShoppingItem(result[key], item)!;
  }
  return result;
}

bool _isBlank(String? value) => value == null || value.trim().isEmpty;

int _compareDates(DateTime? a, DateTime? b) {
  if (a == null && b == null) {
    return 0;
  }
  if (a == null) {
    return -1;
  }
  if (b == null) {
    return 1;
  }
  return a.compareTo(b);
}

/// Merges two records of the same product (same `ref`).
///
/// A user-edited record (`userEdited`) wins over an OFF-only record regardless
/// of timestamps, and its blank fields are preserved (an intentional clear is
/// permanent, ADR-041). Otherwise the record with the later `updatedAt` is the
/// base and blank fields are filled from the other record. The result does not
/// depend on argument order.
Product mergeProduct(Product local, Product incoming) {
  if (local.ref != incoming.ref) {
    throw ArgumentError('mergeProduct called for different product refs');
  }
  if (local == incoming) {
    return local;
  }
  // Pick the "base" record: a user-edited record is authoritative; otherwise
  // later updatedAt wins, with a deterministic tie-break.
  final bool localIsBase;
  if (local.userEdited != incoming.userEdited) {
    localIsBase = local.userEdited;
  } else {
    final int byDate = _compareDates(local.updatedAt, incoming.updatedAt);
    localIsBase = byDate != 0
        ? byDate > 0
        : canonicalJson(local.toJson()).compareTo(canonicalJson(incoming.toJson())) >= 0;
  }
  final Product base = localIsBase ? local : incoming;
  final Product other = localIsBase ? incoming : local;
  final bool preserveCleared = base.userEdited;

  String? pick(String? baseValue, String? otherValue) => preserveCleared
      ? baseValue
      : (_isBlank(baseValue) ? otherValue : baseValue);

  // Photos are content-addressed by photoHash; photoPath is only the local file
  // path on one device. Never pair a hash from one record with a path from the
  // other (a remote path does not exist here and breaks the photo, ADR-052).
  final bool baseHasPhoto = !_isBlank(base.photoHash) || !_isBlank(base.photoPath);
  final bool otherHasPhoto = !_isBlank(other.photoHash) || !_isBlank(other.photoPath);
  // An intentional edit/clear on the base wins (ADR-041); otherwise the newer
  // base photo wins and a base without a photo is filled from the other side.
  final Product photoSource = (preserveCleared || baseHasPhoto || !otherHasPhoto)
      ? base
      : other;
  final String? nextPhotoPath = photoSource.photoPath;
  final String? nextPhotoHash = photoSource.photoHash;

  return base.copyWith(
    localId: base.localId,
    gtin: base.gtin ?? other.gtin,
    name: _isBlank(base.name) ? other.name : base.name,
    brand: pick(base.brand, other.brand),
    photoPath: nextPhotoPath,
    photoHash: nextPhotoHash,
    imageUrl: pick(base.imageUrl, other.imageUrl),
    ingredients: pick(base.ingredients, other.ingredients),
    allergens: pick(base.allergens, other.allergens),
    quantity: pick(base.quantity, other.quantity),
    categories: pick(base.categories, other.categories),
    manufacturer: pick(base.manufacturer, other.manufacturer),
    origin: pick(base.origin, other.origin),
    userEdited: local.userEdited || incoming.userEdited,
    createdAt: _compareDates(local.createdAt, incoming.createdAt) <= 0
        ? local.createdAt
        : incoming.createdAt,
    updatedAt: _compareDates(local.updatedAt, incoming.updatedAt) >= 0
        ? local.updatedAt
        : incoming.updatedAt,
  );
}

/// Merges two members of the same group (same id) symmetrically.
///
/// * owner removal is terminal: if either record has `removedAt`, the removal
///   wins over older active/left records and cannot be undone by a stale sync;
///   the later removal timestamp is kept;
/// * otherwise leave/rejoin is resolved by the later `membershipUpdatedAt`
///   (leave sets `leftAt`, rejoin clears it); if both timestamps are absent or
///   equal, legacy rule: an active record (leftAt == null) wins, otherwise the
///   later leave date is kept;
/// * the owner role is sticky: a member who is an owner in either record stays
///   an owner (role demotion is an explicit local action, not an import);
/// * name/emoji/avatar follow the later `profileUpdatedAt`; equal or missing
///   timestamps use a commutative canonical-value tie-break, and a blank field
///   is always filled from the non-blank side.
GroupMember mergeMember(GroupMember local, GroupMember incoming) {
  if (local.id != incoming.id) {
    throw ArgumentError('mergeMember called for different member ids');
  }
  DateTime? removedAt;
  DateTime? leftAt;
  DateTime? membershipUpdatedAt;
  if (local.removedAt != null || incoming.removedAt != null) {
    final GroupMember removedSource;
    if (local.removedAt == null) {
      removedSource = incoming;
    } else if (incoming.removedAt == null) {
      removedSource = local;
    } else {
      final int byRemoval = _compareDates(local.removedAt, incoming.removedAt);
      removedSource = byRemoval > 0
          ? local
          : byRemoval < 0
              ? incoming
              : canonicalJson(local.toJson()).compareTo(canonicalJson(incoming.toJson())) >= 0
                  ? local
                  : incoming;
    }
    removedAt = removedSource.removedAt;
    leftAt = removedSource.leftAt ?? removedSource.removedAt;
    membershipUpdatedAt = removedSource.membershipUpdatedAt ?? removedSource.removedAt;
  } else {
    final int membershipByTime = _compareDates(
      local.membershipUpdatedAt,
      incoming.membershipUpdatedAt,
    );
    if (membershipByTime > 0) {
      leftAt = local.leftAt;
    } else if (membershipByTime < 0) {
      leftAt = incoming.leftAt;
    } else if (local.leftAt == null || incoming.leftAt == null) {
      leftAt = null;
    } else {
      leftAt = local.leftAt!.isAfter(incoming.leftAt!) ? local.leftAt : incoming.leftAt;
    }
    membershipUpdatedAt =
        membershipByTime >= 0 ? local.membershipUpdatedAt : incoming.membershipUpdatedAt;
  }
  final MemberRole role;
  final int roleByTime = _compareDates(local.roleUpdatedAt, incoming.roleUpdatedAt);
  if (local.role == MemberRole.owner || incoming.role == MemberRole.owner) {
    role = MemberRole.owner;
  } else if (roleByTime > 0) {
    role = local.role;
  } else if (roleByTime < 0) {
    role = incoming.role;
  } else if (local.role == incoming.role) {
    role = local.role;
  } else {
    // Legacy manifests without role_updated_at: deterministic editor wins.
    role = MemberRole.editor;
  }
  final DateTime? roleUpdatedAt = roleByTime >= 0 ? local.roleUpdatedAt : incoming.roleUpdatedAt;
  final int profileByTime = _compareDates(
    local.profileUpdatedAt,
    incoming.profileUpdatedAt,
  );
  final String localProfile = canonicalJson(<String, Object?>{
    'name': local.name,
    'emoji': local.emoji,
    'avatar': local.avatar,
  });
  final String incomingProfile = canonicalJson(<String, Object?>{
    'name': incoming.name,
    'emoji': incoming.emoji,
    'avatar': incoming.avatar,
  });
  final bool takeIncomingProfile = profileByTime != 0
      ? profileByTime < 0
      : incomingProfile.compareTo(localProfile) > 0;
  String pickProfileText(String localValue, String incomingValue) {
    final bool localBlank = _isBlank(localValue);
    final bool incomingBlank = _isBlank(incomingValue);
    if (localBlank != incomingBlank) {
      return incomingBlank ? localValue : incomingValue;
    }
    return takeIncomingProfile ? incomingValue : localValue;
  }

  String? pickProfileAvatar(String? localValue, String? incomingValue) {
    final bool localBlank = _isBlank(localValue);
    final bool incomingBlank = _isBlank(incomingValue);
    if (localBlank != incomingBlank) {
      return incomingBlank ? localValue : incomingValue;
    }
    return takeIncomingProfile ? incomingValue : localValue;
  }

  final DateTime? profileUpdatedAt = profileByTime >= 0
      ? local.profileUpdatedAt
      : incoming.profileUpdatedAt;
  return GroupMember(
    id: local.id,
    name: pickProfileText(local.name, incoming.name),
    emoji: pickProfileText(local.emoji, incoming.emoji),
    avatar: pickProfileAvatar(local.avatar, incoming.avatar),
    role: role,
    joinedAt: local.joinedAt.isBefore(incoming.joinedAt)
        ? local.joinedAt
        : incoming.joinedAt,
    leftAt: leftAt,
    roleUpdatedAt: roleUpdatedAt,
    membershipUpdatedAt: membershipUpdatedAt,
    removedAt: removedAt,
    profileUpdatedAt: profileUpdatedAt,
  );
}

/// Merges the incoming manifest into the local one.
///
/// The local group keeps its id, name and key: a foreign group is merged INTO
/// my group, its authors become members with preserved authorship, and only
/// the local owner stays owner (an imported owner is demoted to editor).
///
/// When [local] is `null`, the incoming manifest is adopted as-is; if [meId]
/// is given and is not a member yet, it is added as owner.
GroupManifest mergeManifest(
  GroupManifest? local,
  GroupManifest incoming, {
  String? meId,
  String? meName,
  String? meEmoji,
  String? meAvatar,
}) {
  if (local == null) {
    final List<GroupMember> members = List<GroupMember>.of(incoming.members);
    if (meId != null && !members.any((GroupMember m) => m.id == meId)) {
      members.add(
        GroupMember(
          id: meId,
          name: meName ?? 'Я',
          emoji: meEmoji ?? '🙂',
          avatar: meAvatar,
          role: MemberRole.owner,
          joinedAt: incoming.members.isEmpty
              ? DateTime.fromMillisecondsSinceEpoch(0)
              : incoming.members.first.joinedAt,
        ),
      );
    }
    return incoming.copyWith(members: members);
  }

  final String? localOwnerId = () {
    for (final GroupMember member in local.members) {
      if (member.role == MemberRole.owner) {
        return member.id;
      }
    }
    return meId;
  }();

  final bool foreignGroup = local.groupId != incoming.groupId;
  final Map<String, GroupMember> merged = <String, GroupMember>{
    for (final GroupMember member in local.members) member.id: member,
  };
  for (final GroupMember incomingMember in incoming.members) {
    final GroupMember? existing = merged[incomingMember.id];
    final GroupMember adjusted;
    if (foreignGroup &&
        incomingMember.role == MemberRole.owner &&
        localOwnerId != null &&
        incomingMember.id != localOwnerId) {
      // Only the owner of MY group stays an owner after a foreign import.
      // Same-group devices keep their real owners (QR join must not demote
      // the creator on the joiner's device).
      adjusted = incomingMember.copyWith(role: MemberRole.editor);
    } else {
      adjusted = incomingMember;
    }
    if (existing == null) {
      merged[incomingMember.id] = adjusted;
    } else if (meId != null && incomingMember.id == meId) {
      // Recovered identity on this device (stable id / restored personal
      // backup, ADR-048): my freshly entered local profile wins for
      // name/emoji; the old avatar is only a fallback when the local one is
      // empty. A join placeholder `editor` must not upgrade a group `viewer`.
      GroupMember self = mergeMember(existing, adjusted);
      final bool placeholder =
          existing.role == MemberRole.editor && existing.roleUpdatedAt == null;
      if (placeholder && adjusted.role != MemberRole.editor) {
        self = self.copyWith(
          role: adjusted.role,
          roleUpdatedAt: adjusted.roleUpdatedAt,
        );
      }
      self = self.copyWith(
        name: _isBlank(existing.name) ? self.name : existing.name,
        emoji: existing.emoji.isNotEmpty ? existing.emoji : self.emoji,
        avatar: !_isBlank(existing.avatar) ? existing.avatar : self.avatar,
        profileUpdatedAt: existing.profileUpdatedAt ?? self.profileUpdatedAt,
      );
      merged[incomingMember.id] = self;
    } else {
      merged[incomingMember.id] = mergeMember(existing, adjusted);
    }
  }

  GroupManifest result = local.copyWith(
    members: List<GroupMember>.unmodifiable(merged.values),
  );

  // Same group on another device: the newer explicit name change wins. A
  // foreign group merged into mine keeps MY group id/name/key (above).
  if (local.groupId == incoming.groupId && incoming.name.trim().isNotEmpty) {
    final DateTime? localAt = local.nameUpdatedAt;
    final DateTime? incomingAt = incoming.nameUpdatedAt;
    bool takeIncoming = false;
    if (incomingAt != null && localAt == null) {
      takeIncoming = true;
    } else if (incomingAt != null && localAt != null) {
      final int byDate = incomingAt.compareTo(localAt);
      takeIncoming = byDate > 0 ||
          (byDate == 0 && incoming.name.compareTo(local.name) > 0);
    }
    if (takeIncoming) {
      result = result.copyWith(name: incoming.name, nameUpdatedAt: incomingAt);
    }
    // Group emoji/avatar converge independently by profile_updated_at, with a
    // canonical tie-break so merging stays commutative and idempotent.
    if (_compareGroupProfile(incoming, local) > 0) {
      result = result.copyWith(
        emoji: incoming.emoji,
        avatar: incoming.avatar,
        profileUpdatedAt: incoming.profileUpdatedAt,
      );
    }
  }
  return result;
}

int _compareGroupProfile(GroupManifest a, GroupManifest b) {
  final int byDate = _compareDates(a.profileUpdatedAt, b.profileUpdatedAt);
  if (byDate != 0) {
    return byDate;
  }
  String key(GroupManifest m) => canonicalJson(<String, Object?>{
    'emoji': m.emoji,
    'avatar': m.avatar ?? '',
  });
  return key(a).compareTo(key(b));
}
