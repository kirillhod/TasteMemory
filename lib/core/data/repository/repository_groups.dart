part of '../tastememory_repository.dart';

/// Parses all local group manifests from settings (ADR-031).
List<GroupManifest> _manifestsFromSettings(Map<String, String> s) {
  final String? raw = s[SettingKeys.groupManifests];
  final List<GroupManifest> result = <GroupManifest>[];
  if (raw != null) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map) {
        for (final Object? value in decoded.values) {
          if (value is Map) {
            final GroupManifest parsed =
                GroupManifest.fromJson(Map<String, dynamic>.from(value));
            // Older manifests stored `left_at` without a membership action
            // timestamp; use the leave date so it can propagate on sync.
            result.add(
              parsed.copyWith(
                members: parsed.members
                    .map(
                      (GroupMember m) => m.leftAt != null && m.membershipUpdatedAt == null
                          ? m.copyWith(membershipUpdatedAt: m.leftAt)
                          : m,
                    )
                    .toList(),
              ),
            );
          }
        }
      }
    } on Object {
      // Broken map -> no groups.
    }
  }
  return result;
}

String? _activeGroupIdFromSettings(Map<String, String> s) {
  final List<GroupManifest> manifests = _manifestsFromSettings(s);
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

mixin _GroupOps on _RepositoryCore {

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
      final List<GroupManifest> manifests = _manifestsFromSettings(await _settingsMap());
      for (final GroupManifest m in manifests) {
        if (m.memberById(me.id) == null) {
          continue;
        }
        final List<GroupMember> members = m.members
            .map(
              (GroupMember x) => x.id == me.id
                  ? x.copyWith(
                      name: cleanName,
                      emoji: emoji,
                      avatar: nextAvatar,
                      profileUpdatedAt: now,
                    )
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

  Future<List<GroupManifest>> readManifests() async =>
      _manifestsFromSettings(await _settingsMap());

  /// Reads the local manifest of [groupId], or the active group when [groupId]
  /// is omitted. An explicit unknown id returns `null`: it must never fall back
  /// to another group's manifest.
  Future<GroupManifest?> readManifest({String? groupId}) async {
    final Map<String, String> s = await _settingsMap();
    final List<GroupManifest> all = _manifestsFromSettings(s);
    if (all.isEmpty) {
      return null;
    }
    final String? wanted = groupId ?? _activeGroupIdFromSettings(s);
    for (final GroupManifest m in all) {
      if (m.groupId == wanted) {
        return m;
      }
    }
    return groupId == null ? all.first : null;
  }

  Future<void> _saveManifest(GroupManifest manifest) async {
    final Map<String, String> s = await _settingsMap();
    final List<GroupManifest> all = _manifestsFromSettings(s);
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
    final List<GroupManifest> all = _manifestsFromSettings(s);
    if (all.isEmpty) {
      return null;
    }
    final String spaceRaw =
        s[SettingKeys.activeSpace] ?? s[SettingKeys.defaultSpace] ?? Space.personal.name;
    if (spaceRaw != Space.group.name) {
      return null;
    }
    return _activeGroupIdFromSettings(s);
  }

  /// Creates a new group. With [sourceGroupId] the new group starts from that
  /// group's base: only MY non-deleted verdicts (value, stars, note) are copied
  /// into the new group; other members' verdicts and opinions never transfer
  /// (ADR-057). Product metadata/photos already live in the global catalog.
  Future<GroupManifest> createGroup({
    required String name,
    bool createNew = false,
    String? sourceGroupId,
    String? emoji,
    String? avatar,
  }) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'empty group name');
    }
    return db.transaction(() async {
      if (!createNew) {
        final GroupManifest? existing = await readManifest();
        if (existing != null) {
          return existing;
        }
      }
      final AuthorProfile me = await _requireProfile();
      final String sourceId = (sourceGroupId ?? '').trim();
      if (sourceId.isNotEmpty) {
        final List<GroupManifest> all = await readManifests();
        if (!all.any((GroupManifest m) => m.groupId == sourceId)) {
          throw ArgumentError.value(sourceGroupId, 'sourceGroupId', 'unknown source group');
        }
      }
      final DateTime now = _now();
      final String cleanEmoji = (emoji ?? '').trim().isEmpty
          ? kDefaultGroupEmoji
          : emoji!.trim();
      final GroupManifest manifest = GroupManifest(
        groupId: _uuid.v4(),
        name: cleanName,
        key: _randomKey(),
        emoji: cleanEmoji,
        avatar: avatar,
        members: <GroupMember>[
          GroupMember(
            id: me.id,
            name: me.name,
            emoji: me.emoji,
            avatar: me.avatar,
            role: MemberRole.owner,
            joinedAt: now,
            profileUpdatedAt: now,
          ),
        ],
        nameUpdatedAt: now,
        profileUpdatedAt: now,
      );
      await _saveManifest(manifest);
      await setSetting(SettingKeys.activeGroupId, manifest.groupId);
      await setActiveSpace(Space.group);
      if (sourceId.isNotEmpty) {
        final List<VerdictRow> sourceVerdicts = await (db.select(db.verdicts)
              ..where(
                (t) =>
                    t.space.equalsValue(Space.group) &
                    t.groupId.equals(sourceId) &
                    t.authorId.equals(me.id) &
                    t.deleted.equals(false),
              ))
            .get();
        if (sourceVerdicts.isNotEmpty) {
          final int version = await _nextVersion(null);
          for (final VerdictRow row in sourceVerdicts) {
            final Verdict copy = Verdict(
              authorId: me.id,
              productRef: row.productRef,
              space: Space.group,
              value: row.value,
              stars: row.stars,
              note: row.note,
              updatedAt: now,
              version: version,
            );
            await db.into(db.verdicts).insertOnConflictUpdate(
              _verdictCompanion(copy, groupId: manifest.groupId),
            );
          }
        }
      }
      return manifest;
    });
  }

  /// Joins a group from a QR/file [invite] (S6.3/S6.7, ADR-031).
  ///
  /// Adds a new group (me as editor) or, if this group is already known,
  /// rejoins it (clears `left_at` and refreshes my profile fields). The joined
  /// group becomes the active context. Invites without a name use the caller's
  /// localized [fallbackName]; core never stores a hard-coded locale string.
  Future<GroupManifest> joinGroup(Invite invite, {String? fallbackName}) async {
    final String groupId = invite.groupId.trim();
    final String key = invite.key.trim();
    final String inviteName = invite.groupName.trim();
    final String groupName =
        inviteName.isNotEmpty ? inviteName : (fallbackName ?? '').trim();
    if (groupId.isEmpty || key.isEmpty) {
      throw ArgumentError('Broken invite: group_id and key are required');
    }
    if (groupName.isEmpty) {
      throw ArgumentError('Group name is required');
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
        if (mine != null && mine.removedAt != null) {
          throw StateError('Removed from the group');
        }
        final List<GroupMember> members = existing.members
            .map(
              (GroupMember m) => m.id == me.id
                  ? m.copyWith(
                      name: me.name,
                      emoji: me.emoji,
                      avatar: me.avatar,
                      leftAt: null,
                      membershipUpdatedAt: now,
                      profileUpdatedAt: now,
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
              membershipUpdatedAt: now,
              profileUpdatedAt: now,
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
        emoji: kDefaultGroupEmoji,
        members: <GroupMember>[
          GroupMember(
            id: me.id,
            name: me.name,
            emoji: me.emoji,
            avatar: me.avatar,
            role: MemberRole.editor,
            joinedAt: now,
            profileUpdatedAt: now,
          ),
        ],
        nameUpdatedAt: now,
        profileUpdatedAt: now,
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
      if (target.removedAt != null) {
        throw StateError('Member was removed');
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

  /// Owner removes another member and all their verdicts in the active group
  /// (ADR-080). The member stays in the manifest as a hidden tombstone
  /// (`removed_at` + `left_at`) so other devices learn the removal and stale
  /// bundles cannot resurrect the member or their verdicts.
  Future<GroupManifest> removeMember({required String memberId}) async {
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final GroupManifest? manifest = await readManifest();
      if (manifest == null) {
        throw StateError('No group yet');
      }
      final GroupMember? actor = manifest.memberById(me.id);
      if (actor == null ||
          actor.leftAt != null ||
          actor.removedAt != null ||
          actor.role != MemberRole.owner) {
        throw StateError('Only the active owner can remove members');
      }
      final GroupMember? target = manifest.memberById(memberId);
      if (target == null) {
        throw ArgumentError.value(memberId, 'memberId', 'unknown member');
      }
      if (target.removedAt != null) {
        return manifest;
      }
      if (target.id == me.id || target.role == MemberRole.owner) {
        throw StateError('The owner cannot be removed');
      }
      final DateTime now = _now();
      final GroupManifest updated = manifest.copyWith(
        members: manifest.members
            .map(
              (GroupMember m) => m.id == memberId
                  ? m.copyWith(
                      leftAt: now,
                      removedAt: now,
                      membershipUpdatedAt: now,
                    )
                  : m,
            )
            .toList(),
      );
      await _saveManifest(updated);
      await (db.delete(db.verdicts)..where(
            (t) =>
                t.space.equalsValue(Space.group) &
                t.groupId.equals(manifest.groupId) &
                t.authorId.equals(memberId),
          ))
          .go();
      await (db.delete(db.groupFreshness)
            ..where(
              (t) => t.groupId.equals(manifest.groupId) & t.authorId.equals(memberId),
            ))
          .go();
      final List<ShoppingListRow> groupLists = await (db.select(db.shoppingLists)
            ..where(
              (t) =>
                  t.space.equalsValue(Space.group) & t.groupId.equals(manifest.groupId),
            ))
          .get();
      final Set<String> listIds = groupLists.map((ShoppingListRow r) => r.id).toSet();
      if (listIds.isNotEmpty) {
        await (db.update(db.shoppingListItems)
              ..where(
                (t) => t.listId.isIn(listIds) & t.assigneeId.equals(memberId),
              ))
            .write(const ShoppingListItemsCompanion(assigneeId: Value<String?>(null)));
      }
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
      final DateTime now = _now();
      final GroupManifest updated = manifest.copyWith(
        members: manifest.members
            .map(
              (GroupMember m) => m.id == me.id
                  ? m.copyWith(leftAt: now, membershipUpdatedAt: now)
                  : m,
            )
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
      if (mine != null && mine.removedAt != null) {
        throw StateError('Removed from the group');
      }
      final List<GroupMember> members = manifest.members
          .map(
            (GroupMember m) => m.id == me.id
                ? m.copyWith(
                    name: me.name,
                    emoji: me.emoji,
                    avatar: me.avatar,
                    leftAt: null,
                    membershipUpdatedAt: now,
                    profileUpdatedAt: now,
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
            membershipUpdatedAt: now,
            profileUpdatedAt: now,
          ),
        );
      }
      final GroupManifest updated = manifest.copyWith(members: members);
      await _saveManifest(updated);
      return updated;
    });
  }

  /// Updates the group profile (name, emoji fallback and optional avatar photo),
  /// mirroring [updateProfile]: omitted [name]/[emoji] keep the current value,
  /// [avatar] omitted keeps it and `null` removes the photo. A group id/key never
  /// change; `nameUpdatedAt` / `profileUpdatedAt` timestamp the changed parts so
  /// same-group devices converge deterministically on sync.
  Future<GroupManifest> updateGroupProfile({
    String? name,
    String? emoji,
    Object? avatar = _unsetValue,
    String? groupId,
  }) async {
    String? cleanName;
    if (name != null) {
      cleanName = name.trim();
      if (cleanName.isEmpty) {
        throw ArgumentError.value(name, 'name', 'empty group name');
      }
    }
    final String? cleanEmoji = emoji == null || emoji.trim().isEmpty ? null : emoji.trim();
    return db.transaction(() async {
      final GroupManifest? manifest = await readManifest(groupId: groupId);
      if (manifest == null) {
        throw StateError('No group yet');
      }
      final AuthorProfile me = await _requireProfile();
      _assertCanWriteGroup(manifest, me);
      final DateTime now = _now();
      final bool profileTouched = emoji != null || !identical(avatar, _unsetValue);
      final String? nextAvatar = identical(avatar, _unsetValue) ? manifest.avatar : avatar as String?;
      final GroupManifest updated = manifest.copyWith(
        name: cleanName ?? manifest.name,
        emoji: cleanEmoji ?? manifest.emoji,
        avatar: nextAvatar,
        nameUpdatedAt: cleanName != null ? now : manifest.nameUpdatedAt,
        profileUpdatedAt: profileTouched ? now : manifest.profileUpdatedAt,
      );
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

}
