import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/merge.dart';

import '../support/fixtures.dart';

// Map-level helpers used only by the invariant tests; production imports
// verdicts/lists one at a time through the pairwise merge functions.
Map<String, Verdict> mergeVerdicts(
  Iterable<Verdict> local,
  Iterable<Verdict> incoming,
) {
  final Map<String, Verdict> result = <String, Verdict>{
    for (final Verdict verdict in local)
      verdictKey(verdict.authorId, verdict.productRef, verdict.space): verdict,
  };
  for (final Verdict verdict in incoming) {
    final String key = verdictKey(
      verdict.authorId,
      verdict.productRef,
      verdict.space,
    );
    result[key] = mergeVerdict(result[key], verdict)!;
  }
  return result;
}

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

void main() {
  group('mergeVerdict (invariants 3, 6, 7)', () {
    test('null handling', () {
      final Verdict v = verdict(author: 'a', productRef: 'p');
      expect(mergeVerdict(null, null), isNull);
      expect(mergeVerdict(null, v), v);
      expect(mergeVerdict(v, null), v);
    });

    test('higher version wins even with an older timestamp (no clock trust)', () {
      final Verdict newerVersion = verdict(
        author: 'a',
        productRef: 'p',
        value: VerdictValue.never,
        version: 2,
        updatedAt: at(-100),
      );
      final Verdict olderVersion = verdict(
        author: 'a',
        productRef: 'p',
        value: VerdictValue.buy,
        version: 1,
        updatedAt: at(100),
      );
      expect(mergeVerdict(olderVersion, newerVersion), newerVersion);
      expect(mergeVerdict(newerVersion, olderVersion), newerVersion);
    });

    test('tombstone with a higher version wins; resurrection with higher version wins back', () {
      final Verdict alive = verdict(author: 'a', productRef: 'p', version: 1);
      final Verdict tombstone = verdict(
        author: 'a',
        productRef: 'p',
        version: 2,
        deleted: true,
      );
      final Verdict resurrected = verdict(
        author: 'a',
        productRef: 'p',
        version: 3,
        value: VerdictValue.neutral,
      );

      expect(mergeVerdict(alive, tombstone)!.deleted, isTrue);
      final Verdict back = mergeVerdict(tombstone, resurrected)!;
      expect(back.version, 3);
      expect(back.deleted, isFalse);
      expect(back.value, VerdictValue.neutral);
    });

    test('same version and same content is a no-op', () {
      final Verdict a = verdict(author: 'a', productRef: 'p', version: 4);
      final Verdict b = verdict(author: 'a', productRef: 'p', version: 4);
      expect(mergeVerdict(a, b), a);
    });

    test('same version with conflicting content is resolved commutatively', () {
      final Verdict buy = verdict(
        author: 'a',
        productRef: 'p',
        value: VerdictValue.buy,
        version: 4,
      );
      final Verdict never = verdict(
        author: 'a',
        productRef: 'p',
        value: VerdictValue.never,
        version: 4,
      );
      final Verdict ab = mergeVerdict(buy, never)!;
      final Verdict ba = mergeVerdict(never, buy)!;
      expect(canonicalJson(ab.toJson()), canonicalJson(ba.toJson()));
      expect(ab, ba);
    });

    test('refuses to merge verdicts of different keys', () {
      final Verdict a = verdict(author: 'a', productRef: 'p');
      final Verdict otherAuthor = verdict(author: 'b', productRef: 'p');
      final Verdict otherProduct = verdict(author: 'a', productRef: 'q');
      final Verdict personal = verdict(
        author: 'a',
        productRef: 'p',
        space: Space.personal,
      );
      expect(() => mergeVerdict(a, otherAuthor), throwsArgumentError);
      expect(() => mergeVerdict(a, otherProduct), throwsArgumentError);
      expect(() => mergeVerdict(a, personal), throwsArgumentError);
    });

    test('no cross-author LWW: both authors survive regardless of clocks', () {
      final List<Verdict> a = <Verdict>[
        verdict(
          author: 'alice',
          productRef: 'p',
          value: VerdictValue.buy,
          version: 9,
          updatedAt: at(-500),
        ),
        verdict(author: 'alice', productRef: 'q', version: 1),
      ];
      final List<Verdict> b = <Verdict>[
        verdict(
          author: 'bob',
          productRef: 'p',
          value: VerdictValue.never,
          version: 1,
          updatedAt: at(500),
        ),
      ];

      final Map<String, Verdict> merged = mergeVerdicts(a, b);
      expect(merged, hasLength(3));
      expect(merged[verdictKey('alice', 'p', Space.group)]!.value, VerdictValue.buy);
      expect(merged[verdictKey('bob', 'p', Space.group)]!.value, VerdictValue.never);
    });
  });

  group('mergeVerdicts is commutative and idempotent (invariant 6)', () {
    List<Verdict> snapshotA() => <Verdict>[
      verdict(author: 'alice', productRef: 'p1', version: 3, value: VerdictValue.buy),
      verdict(author: 'alice', productRef: 'p2', version: 1, deleted: true),
      verdict(author: 'bob', productRef: 'p1', version: 2, value: VerdictValue.never),
      verdict(
        author: 'alice',
        productRef: 'p3',
        space: Space.personal,
        version: 1,
      ),
    ];

    List<Verdict> snapshotB() => <Verdict>[
      verdict(author: 'alice', productRef: 'p1', version: 2, value: VerdictValue.neutral),
      verdict(author: 'alice', productRef: 'p2', version: 2, value: VerdictValue.buy),
      verdict(author: 'bob', productRef: 'p1', version: 3, value: VerdictValue.buy),
      verdict(author: 'bob', productRef: 'p2', version: 1, deleted: true),
    ];

    String canonical(Map<String, Verdict> map) {
      final List<String> lines = map.entries
          .map((MapEntry<String, Verdict> e) => '${e.key}=${canonicalJson(e.value.toJson())}')
          .toList()
        ..sort();
      return lines.join('\n');
    }

    test('order of imports does not change the result', () {
      final Map<String, Verdict> ab = mergeVerdicts(snapshotA(), snapshotB());
      final Map<String, Verdict> ba = mergeVerdicts(snapshotB(), snapshotA());
      expect(canonical(ab), canonical(ba));
    });

    test('re-importing the same bundle changes nothing', () {
      final Map<String, Verdict> once = mergeVerdicts(snapshotA(), snapshotB());
      final Map<String, Verdict> twice = mergeVerdicts(once.values, snapshotB());
      expect(canonical(twice), canonical(once));
    });

    test('merged content is the expected winner per key', () {
      final Map<String, Verdict> merged = mergeVerdicts(snapshotA(), snapshotB());
      expect(merged[verdictKey('alice', 'p1', Space.group)]!.value, VerdictValue.buy);
      expect(merged[verdictKey('bob', 'p1', Space.group)]!.value, VerdictValue.buy);
      expect(merged[verdictKey('alice', 'p2', Space.group)]!.deleted, isFalse);
      expect(merged[verdictKey('bob', 'p2', Space.group)]!.deleted, isTrue);
      expect(merged[verdictKey('alice', 'p3', Space.personal)]!.version, 1);
    });
  });

  group('mergeProduct', () {
    test('later updatedAt wins for scalar fields, blanks are filled', () {
      final Product local = gtinProduct('04605825007430', name: 'Старое имя')
          .copyWith(brand: null, imageUrl: 'https://img/old.jpg');
      final Product incoming = gtinProduct('04605825007430', name: 'Новое имя')
          .copyWith(
            brand: 'Бренд',
            imageUrl: 'https://img/new.jpg',
            ingredients: 'Молоко',
            quantity: '500 г',
            updatedAt: at(10),
          );
      final Product localUpdated = local.copyWith(updatedAt: at(5));

      final Product merged = mergeProduct(localUpdated, incoming);
      expect(merged.name, 'Новое имя');
      expect(merged.brand, 'Бренд');
      expect(merged.imageUrl, 'https://img/new.jpg');
      expect(merged.ingredients, 'Молоко');
      expect(merged.quantity, '500 г');
      expect(merged.updatedAt, at(10));
      expect(mergeProduct(incoming, localUpdated), merged);
    });

    test('blank fields of the base are filled from the other record', () {
      final Product a = gtinProduct('04605825007430', name: 'Name')
          .copyWith(brand: 'Бренд', updatedAt: at(10));
      final Product b = gtinProduct('04605825007430', name: 'Name')
          .copyWith(imageUrl: 'https://img/x.jpg', updatedAt: at(1));
      final Product merged = mergeProduct(a, b);
      expect(merged.brand, 'Бренд');
      expect(merged.imageUrl, 'https://img/x.jpg');
      expect(merged.createdAt, t0);
    });

    test('is commutative with equal timestamps', () {
      final Product a = gtinProduct('04605825007430', name: 'Альфа');
      final Product b = gtinProduct('04605825007430', name: 'Бета')
          .copyWith(brand: 'Бренд', photoPath: '/p.jpg');
      expect(
        canonicalJson(mergeProduct(a, b).toJson()),
        canonicalJson(mergeProduct(b, a).toJson()),
      );
    });

    test('refuses different products', () {
      expect(
        () => mergeProduct(gtinProduct('04605825007430'), gtinProduct('05449000000996')),
        throwsArgumentError,
      );
    });

    test('photos merge by content hash; a newer hash is never paired with an old path', () {
      final String oldHash = List<String>.filled(64, 'a').join();
      final String newHash = List<String>.filled(64, 'b').join();
      final Product local = gtinProduct('04605825007430', name: 'Йогурт').copyWith(
        photoHash: oldHash,
        photoPath: '/local/photos/old.webp',
        updatedAt: at(5),
      );
      final Product incoming = gtinProduct('04605825007430', name: 'Йогурт').copyWith(
        photoHash: newHash,
        photoPath: null,
        updatedAt: at(10),
      );
      final Product merged = mergeProduct(local, incoming);
      expect(merged.photoHash, newHash);
      expect(merged.photoPath, isNull);
      expect(mergeProduct(incoming, local), merged);
    });

    test('a base without a photo is filled from the other record', () {
      final String hash = List<String>.filled(64, 'c').join();
      final Product newerWithoutPhoto = gtinProduct('04605825007430', name: 'Йогурт')
          .copyWith(updatedAt: at(10));
      final Product olderWithPhoto = gtinProduct('04605825007430', name: 'Йогурт').copyWith(
        photoHash: hash,
        photoPath: '/local/photos/p.webp',
        updatedAt: at(1),
      );
      final Product merged = mergeProduct(newerWithoutPhoto, olderWithPhoto);
      expect(merged.photoHash, hash);
      expect(merged.photoPath, '/local/photos/p.webp');
      expect(mergeProduct(olderWithPhoto, newerWithoutPhoto), merged);
    });

    test('user-edited clear keeps the photo empty even if the other record has one', () {
      final String hash = List<String>.filled(64, 'd').join();
      final Product cleared = gtinProduct('04605825007430', name: 'Йогурт').copyWith(
        photoHash: null,
        photoPath: null,
        userEdited: true,
        updatedAt: at(1),
      );
      final Product withPhoto = gtinProduct('04605825007430', name: 'Йогурт').copyWith(
        photoHash: hash,
        photoPath: '/local/photos/p.webp',
        updatedAt: at(100),
      );
      final Product merged = mergeProduct(cleared, withPhoto);
      expect(merged.photoHash, isNull);
      expect(merged.photoPath, isNull);
      expect(mergeProduct(withPhoto, cleared), merged);
    });

    test('user-edited record wins over a newer OFF-only record and keeps intentional blanks (ADR-041)', () {
      final Product edited = gtinProduct('04605825007430', name: 'Мой йогурт').copyWith(
        brand: 'Мой бренд',
        ingredients: null,
        allergens: null,
        userEdited: true,
        updatedAt: at(1),
      );
      final Product offNewer = gtinProduct('04605825007430', name: 'Йогурт OFF').copyWith(
        brand: 'OFF',
        ingredients: 'Молоко',
        allergens: 'молоко',
        updatedAt: at(100),
      );
      final Product ab = mergeProduct(edited, offNewer);
      final Product ba = mergeProduct(offNewer, edited);
      expect(ab.userEdited, isTrue);
      expect(ab.name, 'Мой йогурт');
      expect(ab.brand, 'Мой бренд');
      expect(ab.ingredients, isNull);
      expect(ab.allergens, isNull);
      expect(canonicalJson(ab.toJson()), canonicalJson(ba.toJson()));
      expect(mergeProduct(ab, offNewer), ab);
    });
  });

  group('mergeMember & mergeManifest', () {
    final GroupMember me = member('me', name: 'Me', role: MemberRole.owner);

    test('legacy leave/rejoin without timestamps: active record wins', () {
      final GroupMember left = member('mom', name: 'Мама', leftAt: at(100));
      final GroupMember active = member('mom', name: 'Мама');
      expect(mergeMember(left, active).leftAt, isNull);
      expect(mergeMember(active, left).leftAt, isNull);
    });

    test('leave propagates when membership_updated_at is newer than an active peer', () {
      final GroupMember left = member(
        'mom',
        name: 'Мама',
        leftAt: at(100),
        membershipUpdatedAt: at(100),
      );
      final GroupMember active = member('mom', name: 'Мама');
      final GroupMember ab = mergeMember(left, active);
      final GroupMember ba = mergeMember(active, left);
      expect(ab.leftAt, at(100));
      expect(ba.leftAt, at(100));
      expect(ab.membershipUpdatedAt, at(100));
      expect(canonicalJson(ab.toJson()), canonicalJson(ba.toJson()));
    });

    test('rejoin with a newer membership_updated_at clears the left badge', () {
      final GroupMember left = member(
        'mom',
        name: 'Мама',
        leftAt: at(100),
        membershipUpdatedAt: at(100),
      );
      final GroupMember rejoined = member(
        'mom',
        name: 'Мама',
        membershipUpdatedAt: at(200),
      );
      final GroupMember ab = mergeMember(left, rejoined);
      final GroupMember ba = mergeMember(rejoined, left);
      expect(ab.leftAt, isNull);
      expect(ba.leftAt, isNull);
      expect(ab.membershipUpdatedAt, at(200));
      expect(canonicalJson(ab.toJson()), canonicalJson(ba.toJson()));
    });

    test('owner removal is terminal and wins over stale active or left records', () {
      final GroupMember removed = member(
        'mom',
        name: 'Мама',
        leftAt: at(100),
        membershipUpdatedAt: at(100),
        removedAt: at(100),
      );
      for (final GroupMember other in <GroupMember>[
        member('mom', name: 'Мама'),
        member('mom', name: 'Мама', leftAt: at(50), membershipUpdatedAt: at(50)),
        member('mom', name: 'Мама', membershipUpdatedAt: at(200)),
      ]) {
        final GroupMember ab = mergeMember(removed, other);
        final GroupMember ba = mergeMember(other, removed);
        expect(ab.removedAt, at(100));
        expect(ba.removedAt, at(100));
        expect(ab.leftAt, at(100));
        expect(ba.leftAt, at(100));
        expect(canonicalJson(ab.toJson()), canonicalJson(ba.toJson()));
      }
    });

    test('if both records say left, the later leave date is kept', () {
      final GroupMember a = member('mom', leftAt: at(100));
      final GroupMember b = member('mom', leftAt: at(200));
      expect(mergeMember(a, b).leftAt, at(200));
      expect(mergeMember(b, a).leftAt, at(200));
    });

    test('role changes with a newer role_updated_at win deterministically in both directions', () {
      final GroupMember demoted = member('x', role: MemberRole.viewer).copyWith(roleUpdatedAt: at(10));
      final GroupMember editor = member('x', role: MemberRole.editor).copyWith(roleUpdatedAt: at(5));
      expect(mergeMember(editor, demoted).role, MemberRole.viewer);
      expect(mergeMember(demoted, editor).role, MemberRole.viewer);
      expect(mergeMember(editor, demoted).roleUpdatedAt, at(10));

      final GroupMember promoted = member('x', role: MemberRole.editor).copyWith(roleUpdatedAt: at(20));
      expect(mergeMember(demoted, promoted).role, MemberRole.editor);
      expect(mergeMember(promoted, demoted).role, MemberRole.editor);
    });

    test('roles merge symmetrically', () {
      expect(
        mergeMember(member('x', role: MemberRole.owner), member('x', role: MemberRole.viewer)).role,
        MemberRole.owner,
      );
      expect(
        mergeMember(member('x', role: MemberRole.editor), member('x', role: MemberRole.viewer)).role,
        MemberRole.editor,
      );
      expect(
        mergeMember(member('x', role: MemberRole.viewer), member('x', role: MemberRole.viewer)).role,
        MemberRole.viewer,
      );
    });

    test('member profile fields merge symmetrically by profileUpdatedAt and canonical order', () {
    final DateTime t0 = DateTime.utc(2026, 12, 24, 10);
    GroupMember member(
      String name, {
      String emoji = 'x',
      String? avatar,
      DateTime? profileUpdatedAt,
    }) => GroupMember(
      id: 'bob',
      name: name,
      emoji: emoji,
      avatar: avatar,
      role: MemberRole.editor,
      joinedAt: t0,
      profileUpdatedAt: profileUpdatedAt,
    );

    final GroupMember oldMember = member(
      'Bob',
      emoji: 'a',
      avatar: 'data:old',
      profileUpdatedAt: t0,
    );
    final GroupMember newMember = member(
      'Bobby',
      emoji: 'b',
      avatar: 'data:new',
      profileUpdatedAt: t0.add(const Duration(hours: 1)),
    );
    for (final GroupMember merged in <GroupMember>[
      mergeMember(oldMember, newMember),
      mergeMember(newMember, oldMember),
    ]) {
      expect(merged.name, 'Bobby');
      expect(merged.emoji, 'b');
      expect(merged.avatar, 'data:new');
      expect(merged.profileUpdatedAt, t0.add(const Duration(hours: 1)));
    }

    // Equal timestamps: a deterministic canonical tie-break is commutative.
    final GroupMember a = member('Alice', emoji: 'a', avatar: 'data:a');
    final GroupMember b = member('Zoe', emoji: 'z', avatar: 'data:z');
    final GroupMember ab = mergeMember(a, b);
    final GroupMember ba = mergeMember(b, a);
    expect(ab.name, ba.name);
    expect(ab.emoji, ba.emoji);
    expect(ab.avatar, ba.avatar);

    // A newer record with blank fields still receives non-blank values.
    final GroupMember newerBlank = member(
      '',
      emoji: '',
      avatar: null,
      profileUpdatedAt: t0.add(const Duration(hours: 2)),
    );
    final GroupMember filled = mergeMember(newerBlank, oldMember);
    expect(filled.name, 'Bob');
    expect(filled.emoji, 'a');
    expect(filled.avatar, 'data:old');
  });

  test('same group keeps the real owner when a joiner merges the creator manifest', () {
      final GroupManifest joiner = manifest(
        groupId: 'same',
        name: 'Group',
        key: 'k',
        members: <GroupMember>[
          member('joiner', name: 'Новичок', role: MemberRole.editor),
        ],
      );
      final GroupManifest creator = manifest(
        groupId: 'same',
        name: 'Group',
        key: 'k',
        members: <GroupMember>[
          member('creator', name: 'Создатель', role: MemberRole.owner),
        ],
      );
      final GroupManifest merged = mergeManifest(
        joiner,
        creator,
        meId: 'joiner',
        meName: 'Новичок',
      );
      expect(merged.memberById('creator')!.role, MemberRole.owner);
      expect(merged.memberById('joiner')!.role, MemberRole.editor);
      final GroupManifest hostMerged = mergeManifest(
        creator,
        joiner,
        meId: 'creator',
        meName: 'Создатель',
      );
      expect(hostMerged.memberById('creator')!.role, MemberRole.owner);
      expect(hostMerged.memberById('joiner')!.role, MemberRole.editor);
    });

    test('adopting a foreign group without a local one adds me as owner', () {
      final GroupManifest foreign = manifest(
        groupId: 'foreign',
        name: 'Чужая семья',
        members: <GroupMember>[
          member('other', name: 'Другой', role: MemberRole.owner),
        ],
      );
      final GroupManifest adopted = mergeManifest(
        null,
        foreign,
        meId: 'me',
        meName: 'Me',
      );
      expect(adopted.groupId, 'foreign');
      expect(adopted.members.map((GroupMember m) => m.id), containsAll(<String>['other', 'me']));
      expect(adopted.memberById('me')!.role, MemberRole.owner);
      expect(adopted.memberById('other')!.role, MemberRole.owner);
    });

    test('foreign group merged into mine: my id/name/key stay, authors are preserved, foreign owner is demoted', () {
      final GroupManifest local = manifest(
        groupId: 'mine',
        name: 'Моя семья',
        key: 'my-key',
        members: <GroupMember>[
          me,
          member('wife', name: 'Жена', emoji: '👩', role: MemberRole.editor),
        ],
      );
      final GroupManifest foreign = manifest(
        groupId: 'foreign',
        name: 'Другая',
        key: 'other-key',
        members: <GroupMember>[
          member('stranger', name: 'Чужой', emoji: '🧔', role: MemberRole.owner),
          member('wife', name: 'Жена', emoji: '👩', role: MemberRole.viewer),
        ],
      );
      final GroupManifest merged = mergeManifest(local, foreign, meId: 'me');

      expect(merged.groupId, 'mine');
      expect(merged.name, 'Моя семья');
      expect(merged.key, 'my-key');
      expect(merged.members.map((GroupMember m) => m.id), <String>['me', 'wife', 'stranger']);
      expect(merged.memberById('me')!.role, MemberRole.owner);
      expect(merged.memberById('wife')!.role, MemberRole.editor);
      expect(merged.memberById('stranger')!.role, MemberRole.editor);
    });
  });

  group('shopping list merge (ADR-040)', () {
    test('mergeShoppingList: version wins, tombstone and resurrection, tie-break is commutative', () {
      final ShoppingList older = shoppingList(name: 'Старое', version: 1);
      final ShoppingList newer = shoppingList(name: 'Новое', version: 2, updatedAt: at(-100));
      expect(mergeShoppingList(null, null), isNull);
      expect(mergeShoppingList(older, newer), newer);
      expect(mergeShoppingList(newer, older), newer);

      final ShoppingList tombstone =
          shoppingList(name: 'Новое', version: 3, deleted: true);
      expect(mergeShoppingList(newer, tombstone)!.deleted, isTrue);
      final ShoppingList back = shoppingList(name: 'Снова', version: 4);
      expect(mergeShoppingList(tombstone, back)!.deleted, isFalse);

      final ShoppingList a = shoppingList(name: 'Альфа', version: 5);
      final ShoppingList b = shoppingList(name: 'Бета', version: 5);
      expect(mergeShoppingList(a, b), mergeShoppingList(b, a));
      expect(
        canonicalJson(mergeShoppingList(a, b)!.toJson()),
        canonicalJson(mergeShoppingList(b, a)!.toJson()),
      );
      expect(
        () => mergeShoppingList(shoppingList(id: 'a'), shoppingList(id: 'b')),
        throwsArgumentError,
      );
    });

    test('mergeShoppingItem: version wins, takenQty is not part of merge content, ids may differ', () {
      final ShoppingItem local = shoppingItem(
        id: 'local-uuid',
        productRef: 'p',
        qtyNeeded: 1,
        takenQty: 1,
        version: 1,
      );
      final ShoppingItem remoteSame = shoppingItem(
        id: 'remote-uuid',
        productRef: 'p',
        qtyNeeded: 1,
        version: 1,
      );
      final ShoppingItem mergedTie = mergeShoppingItem(local, remoteSame)!;
      expect(mergeShoppingItem(remoteSame, local), mergedTie);
      expect(canonicalJson(mergedTie.toJson()), canonicalJson(remoteSame.toJson()));
      // Identical planned content returns the local record, keeping progress.
      final ShoppingItem sameId = shoppingItem(
        id: 'local-uuid',
        productRef: 'p',
        qtyNeeded: 1,
        version: 1,
      );
      expect(mergeShoppingItem(local, sameId), local);

      final ShoppingItem remoteNewer = shoppingItem(
        id: 'remote-uuid',
        productRef: 'p',
        qtyNeeded: 5,
        version: 2,
      );
      expect(mergeShoppingItem(local, remoteNewer), remoteNewer);
      expect(mergeShoppingItem(remoteNewer, local), remoteNewer);

      final ShoppingItem tombstone = shoppingItem(
        id: 'remote-uuid',
        productRef: 'p',
        version: 3,
        deleted: true,
      );
      expect(mergeShoppingItem(remoteNewer, tombstone)!.deleted, isTrue);
      expect(
        () => mergeShoppingItem(
          local,
          shoppingItem(productRef: 'q', version: 2),
        ),
        throwsArgumentError,
      );
    });

    test('mergeShoppingLists/Items are commutative and idempotent', () {
      List<ShoppingList> listsA() => <ShoppingList>[
        shoppingList(id: 'l1', name: 'А', version: 2),
        shoppingList(id: 'l2', name: 'Б', version: 1, deleted: true),
      ];
      List<ShoppingList> listsB() => <ShoppingList>[
        shoppingList(id: 'l1', name: 'В', version: 3),
        shoppingList(id: 'l3', name: 'Г', version: 1),
      ];
      String canonLists(Map<String, ShoppingList> m) => (m.entries
            .map((MapEntry<String, ShoppingList> e) =>
                '${e.key}=${canonicalJson(e.value.toJson())}')
            .toList()
          ..sort())
          .join('\n');
      final Map<String, ShoppingList> ab = mergeShoppingLists(listsA(), listsB());
      final Map<String, ShoppingList> ba = mergeShoppingLists(listsB(), listsA());
      expect(canonLists(ab), canonLists(ba));
      expect(canonLists(mergeShoppingLists(ab.values, listsB())), canonLists(ab));
      expect(ab['l1']!.name, 'В');
      expect(ab['l2']!.deleted, isTrue);

      List<ShoppingItem> itemsA() => <ShoppingItem>[
        shoppingItem(id: 'i1', listId: 'l1', productRef: 'p1', qtyNeeded: 1, version: 2),
        shoppingItem(id: 'i2', listId: 'l1', productRef: 'p2', qtyNeeded: 1, version: 1, deleted: true),
      ];
      List<ShoppingItem> itemsB() => <ShoppingItem>[
        shoppingItem(id: 'i1', listId: 'l1', productRef: 'p1', qtyNeeded: 4, version: 3),
        shoppingItem(id: 'other-id', listId: 'l1', productRef: 'p2', qtyNeeded: 2, version: 2),
        shoppingItem(id: 'i3', listId: 'l1', productRef: 'p3', qtyNeeded: 1, version: 1),
      ];
      String canonItems(Map<String, ShoppingItem> m) => (m.entries
            .map((MapEntry<String, ShoppingItem> e) =>
                '${e.key}=${canonicalJson(e.value.toJson())}')
            .toList()
          ..sort())
          .join('\n');
      final Map<String, ShoppingItem> itemsAb = mergeShoppingItems(itemsA(), itemsB());
      final Map<String, ShoppingItem> itemsBa = mergeShoppingItems(itemsB(), itemsA());
      expect(canonItems(itemsAb), canonItems(itemsBa));
      expect(canonItems(mergeShoppingItems(itemsAb.values, itemsB())), canonItems(itemsAb));
      expect(itemsAb[shoppingItemKey('l1', 'p2')]!.deleted, isFalse);
      expect(itemsAb[shoppingItemKey('l1', 'p2')]!.qtyNeeded, 2);
    });
  });
}
