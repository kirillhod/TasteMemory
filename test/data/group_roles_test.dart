import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  test('soft roles sync with timestamps, viewer and left members cannot write group verdicts, leave keeps data', () async {
    final TestHarness alice = TestHarness();
    addTearDown(alice.close);
    await alice.onboard(name: 'Алиса', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Семья');

    final TestHarness bob = TestHarness();
    addTearDown(bob.close);
    await bob.onboard(name: 'Боб');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    final String aliceId = (await alice.repo.myProfile())!.id;
    final String bobId = (await bob.repo.myProfile())!.id;

    // Bob's author bundle teaches Alice about Bob.
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
    expect((await alice.repo.readManifest())!.memberById(bobId)!.role, MemberRole.editor);

    // Owner demotes Bob to viewer; the later role timestamp wins on Bob's device.
    alice.setClock(DateTime.utc(2026, 12, 24, 13));
    await alice.repo.updateMemberRole(memberId: bobId, role: MemberRole.viewer);
    expect((await alice.repo.readManifest())!.memberById(bobId)!.role, MemberRole.viewer);
    await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());
    expect((await bob.repo.readManifest())!.memberById(bobId)!.role, MemberRole.viewer);

    // Personal context stays writable for a viewer: create the card there.
    await bob.repo.setActiveSpace(Space.personal);
    final Product p = await bob.repo.createManualProduct(name: 'Йогурт');
    await expectLater(
      bob.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy),
      throwsStateError,
    );
    // Personal verdicts still work for a viewer.
    await bob.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.buy);

    // Product edits and creation are blocked while the active context is a
    // read-only group (ADR-077); Personal remains writable.
    await bob.repo.setActiveSpace(Space.group);
    await expectLater(
      bob.repo.updateProduct(ref: p.ref, name: 'Нельзя'),
      throwsStateError,
    );
    await expectLater(bob.repo.createManualProduct(name: 'Нельзя'), throwsStateError);
    await expectLater(
      bob.repo.quickAddProduct(gtin14: '04607003121549', name: 'Нельзя'),
      throwsStateError,
    );
    await expectLater(
      bob.repo.deleteProductInContext(p.ref, space: Space.group, groupId: group.groupId),
      throwsStateError,
    );
    await expectLater(
      bob.repo.putVerdictsForProducts(
        <String>[p.ref],
        space: Space.group,
        value: VerdictValue.buy,
        groupId: group.groupId,
      ),
      throwsStateError,
    );
    await expectLater(
      bob.repo.deleteProductsInContext(
        <String>[p.ref],
        space: Space.group,
        groupId: group.groupId,
      ),
      throwsStateError,
    );
    expect(await bob.repo.productByRef(p.ref), isNotNull);
    await bob.repo.setActiveSpace(Space.personal);

    // Owner restores editor; the newer timestamp wins over the older viewer.
    alice.setClock(DateTime.utc(2026, 12, 24, 14));
    await alice.repo.updateMemberRole(memberId: bobId, role: MemberRole.editor);
    await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());
    expect((await bob.repo.readManifest())!.memberById(bobId)!.role, MemberRole.editor);
    await bob.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy);

    // Only the owner changes roles; owner role is not assignable.
    await expectLater(
      bob.repo.updateMemberRole(memberId: aliceId, role: MemberRole.viewer),
      throwsStateError,
    );
    await expectLater(
      alice.repo.updateMemberRole(memberId: bobId, role: MemberRole.owner),
      throwsArgumentError,
    );
    await expectLater(
      alice.repo.updateMemberRole(memberId: aliceId, role: MemberRole.viewer),
      throwsStateError,
    );

    // Leave: data stays, left badge appears, group became read-only for Bob.
    bob.setClock(DateTime.utc(2026, 12, 24, 15));
    await bob.repo.leaveGroup();
    final GroupManifest left = (await bob.repo.readManifest())!;
    expect(left.memberById(bobId)!.leftAt, isNotNull);
    final List<Verdict> verdicts = await bob.repo.watchVerdicts().first;
    expect(
      verdicts.any((Verdict v) => v.authorId == bobId && v.space == Space.group && !v.deleted),
      isTrue,
    );
    await expectLater(
      bob.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.never),
      throwsStateError,
    );
    // The leave propagates to Alice (newer membership timestamp beats her
    // stale active record) and Alice's stale manifest cannot revive Bob.
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
    expect((await alice.repo.readManifest())!.memberById(bobId)!.leftAt, isNotNull);
    await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());
    expect((await bob.repo.readManifest())!.memberById(bobId)!.leftAt, isNotNull);

    // Rejoin removes the badge and restores writing; it also propagates back.
    bob.setClock(DateTime.utc(2026, 12, 24, 16));
    await bob.repo.rejoinGroup();
    expect((await bob.repo.readManifest())!.memberById(bobId)!.leftAt, isNull);
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
    expect((await alice.repo.readManifest())!.memberById(bobId)!.leftAt, isNull);
    await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());
    expect((await bob.repo.readManifest())!.memberById(bobId)!.leftAt, isNull);
    await bob.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.never);
  });
}
