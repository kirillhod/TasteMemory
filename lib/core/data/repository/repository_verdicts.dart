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

  /// Batch [putVerdict] for several products in one transaction. Existing
  /// stars/note are kept when only the value changes; returns rows written.
  Future<int> putVerdictsForProducts(
    Iterable<String> productRefs, {
    required Space space,
    required VerdictValue value,
    String? groupId,
  }) async {
    final List<String> unique = productRefs.toSet().toList(growable: false);
    if (unique.isEmpty) {
      return 0;
    }
    return db.transaction(() async {
      final AuthorProfile me = await _requireProfile();
      final String gid = await _resolveGroupId(space, groupId);
      if (space == Space.group) {
        await _ensureCanWriteGroup(me, gid);
      }
      final DateTime now = _now();
      final int floor = await _versionFloor();
      final Map<String, VerdictRow> prevByRef = <String, VerdictRow>{};
      for (int i = 0; i < unique.length; i += 400) {
        final List<String> chunk = unique.sublist(
          i,
          i + 400 > unique.length ? unique.length : i + 400,
        );
        final List<VerdictRow> rows = await (db.select(db.verdicts)
              ..where(
                (t) =>
                    t.authorId.equals(me.id) &
                    t.space.equalsValue(space) &
                    t.groupId.equals(gid) &
                    t.productRef.isIn(chunk),
              ))
            .get();
        for (final VerdictRow row in rows) {
          prevByRef[row.productRef] = row;
        }
      }
      int written = 0;
      for (final String ref in unique) {
        final VerdictRow? prev = prevByRef[ref];
        final int candidate = (prev?.version ?? 0) + 1;
        final Verdict next = Verdict(
          authorId: me.id,
          productRef: ref,
          space: space,
          value: value,
          stars: prev == null || prev.deleted ? null : prev.stars,
          note: prev == null || prev.deleted ? null : prev.note,
          updatedAt: now,
          version: candidate > floor ? candidate : floor,
          deleted: false,
        );
        await db
            .into(db.verdicts)
            .insertOnConflictUpdate(_verdictCompanion(next, groupId: gid));
        written++;
      }
      for (int i = 0; i < unique.length; i += 400) {
        final List<String> chunk = unique.sublist(
          i,
          i + 400 > unique.length ? unique.length : i + 400,
        );
        await (db.update(db.tryItems)
              ..where(
                (t) => t.productRef.isIn(chunk) & t.status.equalsValue(TryStatus.pending),
              ))
            .write(const TryItemsCompanion(status: Value<TryStatus>(TryStatus.done)));
      }
      return written;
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

  /// Batch form of [addTryItem]: adds pending queue entries in one transaction.
  Future<int> addTryItems(Iterable<String> productRefs) async {
    final List<String> unique = productRefs.toSet().toList(growable: false);
    if (unique.isEmpty) {
      return 0;
    }
    return db.transaction(() async {
      final Map<String, TryRow> existing = <String, TryRow>{};
      for (int i = 0; i < unique.length; i += 400) {
        final List<String> chunk = unique.sublist(
          i,
          i + 400 > unique.length ? unique.length : i + 400,
        );
        final List<TryRow> rows = await (db.select(db.tryItems)
              ..where((t) => t.productRef.isIn(chunk)))
            .get();
        for (final TryRow row in rows) {
          existing[row.productRef] = row;
        }
      }
      final DateTime now = _now();
      int added = 0;
      for (final String ref in unique) {
        final TryRow? row = existing[ref];
        if (row != null && row.status == TryStatus.pending) {
          continue;
        }
        await db.into(db.tryItems).insertOnConflictUpdate(
          TryItemsCompanion.insert(
            productRef: ref,
            addedAt: row?.addedAt.toUtc() ?? now,
            status: TryStatus.pending,
          ),
        );
        added++;
      }
      return added;
    });
  }

  /// Swipe "убрать": the product leaves the queue without a verdict.
  Future<void> removeTryItem(String productRef) async {
    await (db.delete(db.tryItems)..where((t) => t.productRef.equals(productRef))).go();
  }
}
