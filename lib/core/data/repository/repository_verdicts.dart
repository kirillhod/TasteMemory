part of '../tastememory_repository.dart';

mixin _VerdictOps on _RepositoryCore, _GroupOps {
  // ---------------------------------------------------------------------------
  // Verdicts (always written as the current profile)
  // ---------------------------------------------------------------------------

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
        version: await _nextVersion(prev?.version),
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
      final int nextVersion = await _nextVersion(prev.version);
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
              version: Value<int>(nextVersion),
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
      final int nextPersonalVersion = await _nextVersion(personalPrev?.version);
      final int nextGroupVersion = await _nextVersion(group.version);
      final Verdict personal = Verdict(
        authorId: me.id,
        productRef: productRef,
        space: Space.personal,
        value: group.value,
        stars: group.stars,
        note: group.note,
        updatedAt: now,
        version: nextPersonalVersion,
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
              version: Value<int>(nextGroupVersion),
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
}
