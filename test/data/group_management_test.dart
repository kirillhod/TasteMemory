import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  test('core requires explicit names instead of storing a locale default', () async {
    final TestHarness alice = TestHarness();
    final TestHarness bob = TestHarness();
    addTearDown(alice.close);
    addTearDown(bob.close);
    await alice.onboard(withFamily: true);
    await bob.onboard();
    final GroupManifest group = await alice.repo.createGroup(name: 'Семья');
    final Invite nameless = Invite(groupId: group.groupId, key: group.key);

    await expectLater(bob.repo.joinGroup(nameless), throwsArgumentError);
    final GroupManifest joined = await bob.repo.joinGroup(
      nameless,
      fallbackName: 'Group',
    );
    expect(joined.name, 'Group');

    await expectLater(alice.repo.createGroup(name: '   '), throwsArgumentError);
    await expectLater(
      alice.repo.quickAddProduct(gtin14: '04605825007430', name: '  '),
      throwsArgumentError,
    );
  });

  test('per-group freshness is isolated; group actions target requested group; sync context follows active space', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    final Product p = await h.repo.createManualProduct(name: 'Йогурт');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.buy,
    );
    await seedFamilyOpinion(
      h,
      productRef: p.ref,
      productName: 'Йогурт',
      receivedAgo: const Duration(hours: 25),
    );
    final Map<String, Map<String, DateTime>> afterFamily = await h.repo.watchGroupFreshness().first;
    expect(afterFamily[family.groupId]?['mom'], isNotNull);

    final GroupManifest friends = await h.repo.createGroup(name: 'Друзья', createNew: true);
    expect((await h.repo.watchGroupFreshness().first)[friends.groupId], isNull);

    await seedFamilyOpinion(
      h,
      productRef: p.ref,
      productName: 'Йогурт',
      receivedAgo: const Duration(hours: 2),
    );
    final Map<String, Map<String, DateTime>> afterFriends = await h.repo.watchGroupFreshness().first;
    final DateTime familyAt = afterFriends[family.groupId]!['mom']!;
    final DateTime friendsAt = afterFriends[friends.groupId]!['mom']!;
    expect(familyAt.isBefore(friendsAt), isTrue);

    // Actions accept an explicit group id and never switch the active group.
    final GroupManifest renamed =
        await h.repo.updateGroupProfile(name: 'Семья 2', groupId: family.groupId);
    expect(renamed.name, 'Семья 2');
    expect((await h.repo.readManifest(groupId: family.groupId))!.name, 'Семья 2');
    expect((await h.repo.readManifest())!.groupId, friends.groupId);

    final AuthorProfile me = (await h.repo.myProfile())!;
    await h.repo.leaveGroup(groupId: family.groupId);
    expect(
      (await h.repo.readManifest(groupId: family.groupId))!.memberById(me.id)!.leftAt,
      isNotNull,
    );
    expect((await h.repo.readManifest())!.groupId, friends.groupId);
    await h.repo.rejoinGroup(groupId: family.groupId);
    expect(
      (await h.repo.readManifest(groupId: family.groupId))!.memberById(me.id)!.leftAt,
      isNull,
    );

    // Background/foreground LAN sync context: group id while Group space is
    // active, null in Personal.
    expect(await h.repo.activeSyncGroupId(), friends.groupId);
    await h.repo.setActiveSpace(Space.personal);
    expect(await h.repo.activeSyncGroupId(), isNull);
    await h.repo.setActiveGroup(family.groupId);
    await h.repo.setActiveSpace(Space.group);
    expect(await h.repo.activeSyncGroupId(), family.groupId);

    // Removing a group from device deletes only its freshness rows.
    await h.repo.removeGroupFromDevice(family.groupId);
    final Map<String, Map<String, DateTime>> afterRemove = await h.repo.watchGroupFreshness().first;
    expect(afterRemove.containsKey(family.groupId), isFalse);
    expect(afterRemove[friends.groupId], isNotNull);
  });
}
