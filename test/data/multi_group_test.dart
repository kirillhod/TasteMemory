import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  test('creating a group from another group copies only my verdicts, not other members (ADR-057)', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Я', withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    final String meId = (await h.repo.myProfile())!.id;
    final Product yogurt = await h.repo.createManualProduct(name: 'Йогурт');
    final Product kefir = await h.repo.createManualProduct(name: 'Кефир');
    await h.repo.putVerdict(
      productRef: yogurt.ref,
      space: Space.group,
      value: VerdictValue.buy,
      stars: 4,
      note: 'моё',
    );
    await seedFamilyOpinion(
      h,
      productRef: yogurt.ref,
      productName: 'Йогурт',
      value: VerdictValue.never,
      note: 'мамино',
    );
    // Kefir has only someone else's opinion in the source group.
    await seedFamilyOpinion(
      h,
      productRef: kefir.ref,
      productName: 'Кефир',
      value: VerdictValue.buy,
      authorId: 'dad',
      authorName: 'Папа',
    );

    final GroupManifest friends = await h.repo.createGroup(
      name: 'Друзья',
      createNew: true,
      sourceGroupId: family.groupId,
    );
    expect(friends.members, hasLength(1));
    expect(friends.members.single.id, meId);
    expect(friends.members.single.role, MemberRole.owner);
    expect(friends.groupId, isNot(family.groupId));

    final List<Verdict> copied =
        await h.repo.watchVerdictsFor(space: Space.group, groupId: friends.groupId).first;
    expect(copied, hasLength(1));
    expect(copied.single.authorId, meId);
    expect(copied.single.productRef, yogurt.ref);
    expect(copied.single.value, VerdictValue.buy);
    expect(copied.single.stars, 4);
    expect(copied.single.note, 'моё');
    expect(copied.where((Verdict v) => v.authorId != meId), isEmpty);

    // Source group keeps all its opinions.
    final List<Verdict> source =
        await h.repo.watchVerdictsFor(space: Space.group, groupId: family.groupId).first;
    expect(source, hasLength(3));

    // Exporting the new group carries only my copied verdict/product.
    final ExportBundle bundle =
        await h.repo.buildGroupExportBundle(groupId: friends.groupId);
    expect(bundle.verdicts, hasLength(1));
    expect(bundle.verdicts.single.authorId, meId);
    expect(bundle.verdicts.single.productRef, yogurt.ref);
    expect(bundle.products.map((Product p) => p.ref), <String>[yogurt.ref]);
  });

  test('multiple groups isolate verdicts/exports; transfer copies only my verdict; remove group is local', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Я', withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    final Product p = await h.repo.createManualProduct(name: 'Йогурт');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'семейный',
    );

    final GroupManifest friends = await h.repo.createGroup(name: 'Друзья', createNew: true);
    expect((await h.repo.readManifests()).map((GroupManifest m) => m.groupId).toSet(), <String>{
      family.groupId,
      friends.groupId,
    });
    expect((await h.repo.readManifest())!.groupId, friends.groupId);
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.never,
      note: 'для вечеринки',
    );

    final List<Verdict> familyVerdicts =
        await h.repo.watchVerdictsFor(space: Space.group, groupId: family.groupId).first;
    final List<Verdict> friendsVerdicts =
        await h.repo.watchVerdictsFor(space: Space.group, groupId: friends.groupId).first;
    expect(familyVerdicts.single.note, 'семейный');
    expect(friendsVerdicts.single.note, 'для вечеринки');

    final ExportBundle familyExport = await h.repo.buildGroupExportBundle(groupId: family.groupId);
    final ExportBundle friendsExport = await h.repo.buildGroupExportBundle(groupId: friends.groupId);
    expect(familyExport.manifest!.groupId, family.groupId);
    expect(familyExport.verdicts.single.note, 'семейный');
    expect(friendsExport.manifest!.groupId, friends.groupId);
    expect(friendsExport.verdicts.single.note, 'для вечеринки');

    // A foreign opinion in the family group must not be copied to friends.
    final String meId = (await h.repo.myProfile())!.id;
    final GroupManifest familyWithFriend = family.copyWith(
      members: <GroupMember>[
        ...family.members,
        GroupMember(
          id: 'friend',
          name: 'Друг',
          emoji: '🙂',
          role: MemberRole.editor,
          joinedAt: DateTime.utc(2026, 12, 24),
        ),
      ],
    );
    final ExportBundle friendBundle = ExportBundle(
      exportedAt: DateTime.utc(2026, 12, 24),
      exportKind: ExportKind.group,
      manifest: familyWithFriend,
      authors: <AuthorProfile>[
        AuthorProfile(id: meId, name: 'Я'),
        AuthorProfile(id: 'friend', name: 'Друг'),
      ],
      products: <Product>[p],
      verdicts: <Verdict>[
        Verdict(
          authorId: 'friend',
          productRef: p.ref,
          space: Space.group,
          value: VerdictValue.neutral,
          updatedAt: DateTime.utc(2026, 12, 24),
          version: 1,
        ),
      ],
    );
    await h.repo.importBundle(friendBundle);

    // Share MY friends verdict into the family group: friend's opinion stays.
    await h.repo.transferProductToGroup(
      productRef: p.ref,
      targetGroupId: family.groupId,
      sourceSpace: Space.group,
      sourceGroupId: friends.groupId,
    );
    final List<Verdict> familyAfter =
        await h.repo.watchVerdictsFor(space: Space.group, groupId: family.groupId).first;
    expect(familyAfter.where((Verdict v) => v.authorId == meId).single.value, VerdictValue.never);
    expect(familyAfter.where((Verdict v) => v.authorId == 'friend').single.value, VerdictValue.neutral);

    // Now share from family to friends: only my verdict is copied, not friend's.
    await h.repo.transferProductToGroup(
      productRef: p.ref,
      targetGroupId: friends.groupId,
      sourceSpace: Space.group,
      sourceGroupId: family.groupId,
    );
    final List<Verdict> friendsAfter =
        await h.repo.watchVerdictsFor(space: Space.group, groupId: friends.groupId).first;
    expect(friendsAfter.every((Verdict v) => v.authorId == meId), isTrue);
    expect(friendsAfter.length, 1);

    // Removing a group from the device leaves the other group intact.
    await h.repo.removeGroupFromDevice(friends.groupId);
    expect((await h.repo.readManifests()).single.groupId, family.groupId);
    expect(
      await h.repo.watchVerdictsFor(space: Space.group, groupId: friends.groupId).first,
      isEmpty,
    );
    expect(
      await h.repo.watchVerdictsFor(space: Space.group, groupId: family.groupId).first,
      isNotEmpty,
    );
  });
}
