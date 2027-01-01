import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  test('readManifest returns null for an explicit unknown group id', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    final GroupManifest group = await h.repo.createGroup(name: 'Family');

    expect((await h.repo.readManifest(groupId: group.groupId))!.groupId, group.groupId);
    expect(await h.repo.readManifest(groupId: 'ghost-group'), isNull);
    // Without an explicit id the active group is still resolved.
    expect((await h.repo.readManifest())!.groupId, group.groupId);
  });

  test('writes with an explicit unknown group id are rejected, nothing is stored', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    await h.repo.createGroup(name: 'Family');
    final Product p = await h.repo.createManualProduct(name: 'Milk');

    await expectLater(
      h.repo.putVerdict(
        productRef: p.ref,
        space: Space.group,
        value: VerdictValue.buy,
        groupId: 'ghost-group',
      ),
      throwsStateError,
    );
    await expectLater(
      h.repo.deleteVerdict(productRef: p.ref, space: Space.group, groupId: 'ghost-group'),
      throwsStateError,
    );
    await expectLater(
      h.repo.deleteProductInContext(p.ref, space: Space.group, groupId: 'ghost-group'),
      throwsStateError,
    );
    await expectLater(
      h.repo.createShoppingList(name: 'Trip', space: Space.group, groupId: 'ghost-group'),
      throwsStateError,
    );
    await expectLater(
      h.repo.shareProduct(
        productRef: p.ref,
        targetSpace: Space.group,
        targetGroupId: 'ghost-group',
        sourceSpace: Space.personal,
      ),
      throwsArgumentError,
    );

    expect(await h.repo.watchVerdicts().first, isEmpty);
    expect(await h.repo.productByRef(p.ref), isNotNull);
  });

  test('viewer and left member cannot update the group profile', () async {
    final TestHarness alice = TestHarness();
    addTearDown(alice.close);
    await alice.onboard(name: 'Alice', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Family');

    final TestHarness bob = TestHarness();
    addTearDown(bob.close);
    await bob.onboard(name: 'Bob');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    final String bobId = (await bob.repo.myProfile())!.id;
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());

    alice.setClock(DateTime.utc(2026, 12, 24, 13));
    await alice.repo.updateMemberRole(memberId: bobId, role: MemberRole.viewer);
    await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());
    expect((await bob.repo.readManifest())!.memberById(bobId)!.role, MemberRole.viewer);

    await expectLater(
      bob.repo.updateGroupProfile(name: 'Hacked', emoji: 'x'),
      throwsStateError,
    );
    expect((await bob.repo.readManifest())!.name, 'Family');
    expect((await bob.repo.readManifest())!.emoji, isNot('x'));

    // Left member is read-only too.
    await bob.repo.leaveGroup();
    await expectLater(bob.repo.updateGroupProfile(name: 'Again'), throwsStateError);
    expect((await bob.repo.readManifest())!.name, 'Family');
  });

  test('viewer cannot merge manual duplicates, even from Personal when a group is affected', () async {
    final TestHarness alice = TestHarness();
    addTearDown(alice.close);
    await alice.onboard(name: 'Alice', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Family');
    final Product keep = await alice.repo.createManualProduct(name: 'Milk');
    final Product drop = await alice.repo.createManualProduct(name: 'Milk duplicate');

    final TestHarness bob = TestHarness();
    addTearDown(bob.close);
    await bob.onboard(name: 'Bob');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    final String bobId = (await bob.repo.myProfile())!.id;
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
    await alice.repo.updateMemberRole(memberId: bobId, role: MemberRole.viewer);
    await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());

    await expectLater(
      bob.repo.mergeProducts(keepRef: keep.ref, dropRef: drop.ref),
      throwsStateError,
    );
    expect(await bob.repo.productByRef(drop.ref), isNotNull);

    // In Personal the merge still touches the group origin/verdict contexts
    // where Bob is a viewer, so it is refused there too.
    await bob.repo.setActiveSpace(Space.personal);
    await expectLater(
      bob.repo.mergeProducts(keepRef: keep.ref, dropRef: drop.ref),
      throwsStateError,
    );
    expect(await bob.repo.productByRef(drop.ref), isNotNull);

    // The owner can merge as before.
    final Product merged = await alice.repo.mergeProducts(keepRef: keep.ref, dropRef: drop.ref);
    expect(merged.ref, keep.ref);
    expect(await alice.repo.productByRef(drop.ref), isNull);
  });
}
