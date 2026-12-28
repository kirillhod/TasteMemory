import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/catalog/domain/catalog_view.dart';

import '../support/test_harness.dart';

Future<List<String>> _visibleRefs(
  TasteMemoryRepository repo,
  Space space, {
  String? groupId,
}) async {
  final List<Product> products = await repo.watchProducts().first;
  final List<Verdict> verdicts = await repo.watchVerdictsFor(space: space, groupId: groupId).first;
  final List<Verdict> all = await repo.watchVerdicts().first;
  final Map<String, Set<({Space space, String groupId})>> origins =
      await repo.watchProductOrigins().first;
  final AuthorProfile me = (await repo.myProfile())!;
  final GroupManifest? manifest =
      space == Space.group ? await repo.readManifest(groupId: groupId) : null;
  return buildCatalog(
    products: products,
    verdicts: verdicts,
    otherVerdictRefs: <String>{for (final Verdict v in all) v.productRef},
    origins: origins,
    myId: me.id,
    space: space,
    manifest: manifest,
  ).map((CatalogRow r) => r.product.ref).toList();
}

void main() {
  setUpTestHarness();

  test('creating a group from another group copies only my verdicts, not other members (ADR-057)', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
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
    await h.onboard(name: 'Me', withFamily: true);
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
        AuthorProfile(id: meId, name: 'Me'),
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
    await h.repo.shareProduct(
      productRef: p.ref,
      targetSpace: Space.group,
      targetGroupId: family.groupId,
      sourceSpace: Space.group,
      sourceGroupId: friends.groupId,
    );
    final List<Verdict> familyAfter =
        await h.repo.watchVerdictsFor(space: Space.group, groupId: family.groupId).first;
    expect(familyAfter.where((Verdict v) => v.authorId == meId).single.value, VerdictValue.never);
    expect(familyAfter.where((Verdict v) => v.authorId == 'friend').single.value, VerdictValue.neutral);

    // Now share from family to friends: only my verdict is copied, not friend's.
    await h.repo.shareProduct(
      productRef: p.ref,
      targetSpace: Space.group,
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

  test('sharing an unrated personal card into a group keeps it in both contexts (ADR-077)', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    await h.repo.setActiveSpace(Space.personal);
    final Product p = await h.repo.createManualProduct(name: 'Домашний');

    expect(await _visibleRefs(h.repo, Space.personal), <String>[p.ref]);
    expect(await _visibleRefs(h.repo, Space.group, groupId: family.groupId), isEmpty);

    // Card-only share: no verdict is invented, an explicit group origin is added.
    final Verdict? copied = await h.repo.shareProduct(
      productRef: p.ref,
      targetSpace: Space.group,
      targetGroupId: family.groupId,
      sourceSpace: Space.personal,
    );
    expect(copied, isNull);
    expect(await _visibleRefs(h.repo, Space.personal), <String>[p.ref]);
    expect(await _visibleRefs(h.repo, Space.group, groupId: family.groupId), <String>[p.ref]);
    final Map<String, Set<({Space space, String groupId})>> origins =
        await h.repo.watchProductOrigins().first;
    expect(
      origins[p.ref],
      containsAll(<({Space space, String groupId})>[
        (space: Space.personal, groupId: ''),
        (space: Space.group, groupId: family.groupId),
      ]),
    );

    // The group bundle carries the unrated card metadata, never any verdict.
    final ExportBundle bundle = await h.repo.buildGroupExportBundle(groupId: family.groupId);
    expect(bundle.products.map((Product x) => x.ref), contains(p.ref));
    expect(bundle.verdicts, isEmpty);

    // Rating the card in the group keeps the shared card in Personal too.
    await h.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy);
    expect(await _visibleRefs(h.repo, Space.personal), <String>[p.ref]);
    expect(await _visibleRefs(h.repo, Space.group, groupId: family.groupId), <String>[p.ref]);

    // Deleting the card in Personal removes only the Personal origin/verdict.
    await h.repo.deleteProductInContext(p.ref, space: Space.personal);
    expect(await _visibleRefs(h.repo, Space.personal), isEmpty);
    expect(await _visibleRefs(h.repo, Space.group, groupId: family.groupId), <String>[p.ref]);
    expect(await h.repo.productByRef(p.ref), isNotNull);
  });

  test('sharing a rated card to Personal copies only my verdict; left groups are not writable targets (ADR-077)', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    final String meId = (await h.repo.myProfile())!.id;

    await h.repo.setActiveSpace(Space.personal);
    final Product rated = await h.repo.createManualProduct(name: 'Лимонад');
    await h.repo.putVerdict(
      productRef: rated.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      note: 'моё',
    );
    final Verdict? toGroup = await h.repo.shareProduct(
      productRef: rated.ref,
      targetSpace: Space.group,
      targetGroupId: family.groupId,
      sourceSpace: Space.personal,
    );
    expect(toGroup!.note, 'моё');

    // Group card without any verdict, shared to Personal: Personal origin added;
    // it stays visible there after it gets a group rating.
    await h.repo.setActiveSpace(Space.group);
    final Product groupCard = await h.repo.createManualProduct(name: 'Групповой');
    final Verdict? toPersonal = await h.repo.shareProduct(
      productRef: groupCard.ref,
      targetSpace: Space.personal,
      sourceSpace: Space.group,
      sourceGroupId: family.groupId,
    );
    expect(toPersonal, isNull);
    expect(await _visibleRefs(h.repo, Space.personal), containsAll(<String>[rated.ref, groupCard.ref]));
    await h.repo.putVerdict(
      productRef: groupCard.ref,
      space: Space.group,
      value: VerdictValue.neutral,
    );
    expect(await _visibleRefs(h.repo, Space.personal), contains(groupCard.ref));

    // Personal backup carries the shared card metadata but no group verdicts.
    final ExportBundle backup = await h.repo.buildPersonalBackupBundle();
    expect(backup.products.map((Product x) => x.ref), contains(groupCard.ref));
    expect(backup.verdicts.every((Verdict v) => v.space == Space.personal), isTrue);
    expect(backup.verdicts.any((Verdict v) => v.productRef == groupCard.ref), isFalse);

    // Rated group card shared to Personal copies my verdict, source stays.
    final Product ratedGroup = await h.repo.createManualProduct(name: 'Групповой с оценкой');
    await h.repo.putVerdict(
      productRef: ratedGroup.ref,
      space: Space.group,
      value: VerdictValue.never,
      note: 'не берём',
    );
    final Verdict? copied = await h.repo.shareProduct(
      productRef: ratedGroup.ref,
      targetSpace: Space.personal,
      sourceSpace: Space.group,
      sourceGroupId: family.groupId,
    );
    expect(copied!.space, Space.personal);
    expect(copied.note, 'не берём');
    expect(copied.authorId, meId);
    final List<Verdict> all = await h.repo.watchVerdicts().first;
    expect(
      all.any(
        (Verdict v) =>
            v.productRef == ratedGroup.ref && v.space == Space.group && v.authorId == meId,
      ),
      isTrue,
    );

    // After leaving the group it is no longer a writable share target.
    await h.repo.leaveGroup();
    await h.repo.setActiveSpace(Space.personal);
    await expectLater(
      h.repo.shareProduct(
        productRef: rated.ref,
        targetSpace: Space.group,
        targetGroupId: family.groupId,
        sourceSpace: Space.personal,
      ),
      throwsStateError,
    );
  });
}
