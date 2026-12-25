import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/files/device_identity.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/invite.dart';

import '../support/test_harness.dart';

const String _gtin = '04605825007430';

void main() {
  setUpTestHarness();

  test('ADR-048: fresh onboarding derives a stable authorId and falls back to UUID', () async {
    final TestHarness a = TestHarness();
    final TestHarness b = TestHarness();
    final TestHarness c = TestHarness();
    final TestHarness fallback = TestHarness();
    addTearDown(a.close);
    addTearDown(b.close);
    addTearDown(c.close);
    addTearDown(fallback.close);
    a.deviceIdentity.androidIdValue = 'same-device';
    b.deviceIdentity.androidIdValue = 'same-device';
    c.deviceIdentity.androidIdValue = 'other-device';

    await a.repo.completeOnboarding(name: 'Алиса', emoji: '🦊', withFamily: false);
    await b.repo.completeOnboarding(name: 'Алиса', emoji: '🦊', withFamily: false);
    await c.repo.completeOnboarding(name: 'Алиса', emoji: '🦊', withFamily: false);
    await fallback.repo.completeOnboarding(name: 'Алиса', emoji: '🦊', withFamily: false);

    final String expected = authorIdFromAndroidId('same-device');
    expect(await a.myId(), expected);
    expect(await b.myId(), expected);
    expect(await c.myId(), isNot(expected));
    expect(
      await fallback.myId(),
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')),
    );
  });

  test('ADR-048: personal backup on a new phone adopts its profile id and group identity', () async {
    final DateTime t0 = DateTime.utc(2027, 1, 1, 10);
    const String avatar = 'data:image/png;base64,AAAA';
    final TestHarness oldPhone = TestHarness(clock: () => t0);
    addTearDown(oldPhone.close);
    oldPhone.deviceIdentity.androidIdValue = 'old-phone';
    await oldPhone.repo.completeOnboarding(name: 'Алиса', emoji: '🦊', withFamily: true);
    await oldPhone.repo.updateProfile(name: 'Алиса', emoji: '🦊', avatar: avatar);
    final String oldId = await oldPhone.myId();
    final GroupManifest group = await oldPhone.repo.createGroup(name: 'Семья');
    final Product shared = await oldPhone.repo.quickAddProduct(gtin14: _gtin, name: 'Йогурт');
    final Verdict oldGroupVerdict = await oldPhone.repo.putVerdict(
      productRef: shared.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'старое групповое',
    );
    final Product personal = await oldPhone.repo.createManualProduct(name: 'Домашний суп');
    await oldPhone.repo.putVerdict(
      productRef: personal.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      note: 'личное',
    );
    final ExportBundle backup = await oldPhone.repo.buildPersonalBackupBundle();
    expect(backup.profile?.id, oldId);
    final ExportBundle groupExport = await oldPhone.repo.buildGroupExportBundle();

    final DateTime t1 = t0.add(const Duration(days: 1));
    final TestHarness newPhone = TestHarness(clock: () => t1);
    addTearDown(newPhone.close);
    newPhone.deviceIdentity.androidIdValue = 'new-phone';
    await newPhone.repo.completeOnboarding(name: 'Боб', emoji: '🙂', withFamily: false);
    final String tempId = await newPhone.myId();
    expect(tempId, isNot(oldId));
    // Local data created before the restore belongs to the same person after adoption.
    final Product localProduct = await newPhone.repo.createManualProduct(name: 'Новое');
    await newPhone.repo.putVerdict(
      productRef: localProduct.ref,
      space: Space.personal,
      value: VerdictValue.neutral,
      note: 'после установки',
    );

    await newPhone.repo.importBundle(backup);
    expect(await newPhone.myId(), oldId);
    expect(await newPhone.repo.getSetting(SettingKeys.profileId), oldId);
    final AuthorProfile me = (await newPhone.repo.myProfile())!;
    expect(me.name, 'Алиса');
    expect(me.emoji, '🦊');
    expect(me.avatar, avatar);
    final List<Verdict> personalRows = await newPhone.repo.watchVerdicts().first;
    expect(personalRows.where((Verdict v) => v.authorId == tempId), isEmpty);
    expect(personalRows.where((Verdict v) => v.authorId != oldId), isEmpty);
    expect(
      personalRows.singleWhere((Verdict v) => v.productRef == personal.ref).note,
      'личное',
    );
    expect(
      personalRows.singleWhere((Verdict v) => v.productRef == localProduct.ref).note,
      'после установки',
    );
    expect(
      (await newPhone.repo.watchAuthors().first).any((AuthorProfile a) => a.id == tempId),
      isFalse,
    );

    // Join the old group: the restored id is the same member, no duplicate.
    await newPhone.repo.joinGroup(Invite.fromManifest(group));
    await newPhone.repo.importBundle(groupExport);
    final GroupManifest manifest = (await newPhone.repo.readManifest())!;
    expect(manifest.members.where((GroupMember m) => m.id == oldId), hasLength(1));
    expect(manifest.members, hasLength(1));
    final GroupMember member = manifest.memberById(oldId)!;
    expect(member.role, MemberRole.owner);
    expect(member.joinedAt.toUtc(), t0);
    expect(member.name, 'Алиса');

    final Verdict atNew = (await newPhone.repo.watchVerdicts().first)
        .singleWhere((Verdict v) => v.space == Space.group && v.authorId == oldId);
    expect(atNew.note, 'старое групповое');
    final Verdict edited = await newPhone.repo.putVerdict(
      productRef: shared.ref,
      space: Space.group,
      value: VerdictValue.never,
      note: 'новое групповое',
    );
    expect(edited.authorId, oldId);
    expect(edited.version, greaterThan(oldGroupVerdict.version));
  });

  test('ADR-048: reinstall keeps local profile/role and pre-sync write beats old version', () async {
    final DateTime t0 = DateTime.utc(2027, 2, 1, 9);
    const String oldAvatar = 'data:image/png;base64,BBBB';
    final TestHarness oldPhone = TestHarness(clock: () => t0);
    addTearDown(oldPhone.close);
    oldPhone.deviceIdentity.androidIdValue = 'stable-phone';
    await oldPhone.repo.completeOnboarding(name: 'Старое имя', emoji: '🦊', withFamily: true);
    await oldPhone.repo.updateProfile(name: 'Старое имя', emoji: '🦊', avatar: oldAvatar);
    final String oldId = await oldPhone.myId();
    final GroupManifest group = await oldPhone.repo.createGroup(name: 'Семья');
    final Product product = await oldPhone.repo.quickAddProduct(gtin14: _gtin, name: 'Йогурт');
    final Verdict oldVerdict = await oldPhone.repo.putVerdict(
      productRef: product.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'старое',
    );
    final ExportBundle groupExport = await oldPhone.repo.buildGroupExportBundle();

    final DateTime t1 = t0.add(const Duration(days: 2));
    final TestHarness newPhone = TestHarness(clock: () => t1);
    addTearDown(newPhone.close);
    newPhone.deviceIdentity.androidIdValue = 'stable-phone';
    await newPhone.repo.completeOnboarding(name: 'Новое имя', emoji: '😎', withFamily: false);
    expect(await newPhone.myId(), oldId);
    await newPhone.repo.joinGroup(Invite.fromManifest(group));
    await newPhone.repo.quickAddProduct(gtin14: _gtin, name: 'Йогурт');
    final Verdict preSync = await newPhone.repo.putVerdict(
      productRef: product.ref,
      space: Space.group,
      value: VerdictValue.never,
      note: 'новое',
    );
    expect(preSync.version, greaterThan(oldVerdict.version));

    // Old bundle arrives later: the newer pre-sync write must survive, role and
    // joinedAt come from the group, local name/emoji win, old avatar is fallback.
    await newPhone.repo.importBundle(groupExport);
    final Verdict kept = (await newPhone.repo.watchVerdicts().first)
        .singleWhere((Verdict v) => v.space == Space.group && v.authorId == oldId);
    expect(kept.value, VerdictValue.never);
    expect(kept.note, 'новое');
    expect(kept.version, preSync.version);

    final GroupManifest manifest = (await newPhone.repo.readManifest())!;
    expect(manifest.members.where((GroupMember m) => m.id == oldId), hasLength(1));
    final GroupMember member = manifest.memberById(oldId)!;
    expect(member.role, MemberRole.owner);
    expect(member.joinedAt.toUtc(), t0);
    expect(member.name, 'Новое имя');
    expect(member.emoji, '😎');
    expect(member.avatar, oldAvatar);

    final Verdict edited = await newPhone.repo.putVerdict(
      productRef: product.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'после синхронизации',
    );
    expect(edited.version, preSync.version + 1);
  });

  test('ADR-048: recovered viewer stays viewer and does not duplicate the member', () async {
    final DateTime t0 = DateTime.utc(2027, 3, 1, 12);
    final TestHarness alice = TestHarness(clock: () => t0);
    final TestHarness bob = TestHarness(clock: () => t0);
    addTearDown(alice.close);
    addTearDown(bob.close);
    await alice.repo.completeOnboarding(name: 'Алиса', emoji: '🙂', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Семья');
    bob.deviceIdentity.androidIdValue = 'bob-phone';
    await bob.repo.completeOnboarding(name: 'Боб', emoji: '🙂', withFamily: false);
    final String bobId = await bob.myId();
    await bob.repo.joinGroup(Invite.fromManifest(group));
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
    await alice.repo.updateMemberRole(memberId: bobId, role: MemberRole.viewer);
    final DateTime joinedAt =
        (await alice.repo.readManifest())!.memberById(bobId)!.joinedAt;
    final GroupManifest current = (await alice.repo.readManifest())!;
    final ExportBundle groupExport = await alice.repo.buildGroupExportBundle();

    final TestHarness bob2 = TestHarness(clock: () => t0.add(const Duration(hours: 1)));
    addTearDown(bob2.close);
    bob2.deviceIdentity.androidIdValue = 'bob-phone';
    await bob2.repo.completeOnboarding(name: 'Боб новое', emoji: '😀', withFamily: false);
    expect(await bob2.myId(), bobId);
    await bob2.repo.joinGroup(Invite.fromManifest(current));
    await bob2.repo.importBundle(groupExport);

    final GroupManifest manifest = (await bob2.repo.readManifest())!;
    expect(manifest.members.where((GroupMember m) => m.id == bobId), hasLength(1));
    final GroupMember member = manifest.memberById(bobId)!;
    expect(member.role, MemberRole.viewer);
    expect(member.joinedAt.toUtc(), joinedAt.toUtc());
    expect(member.name, 'Боб новое');
    expect(member.emoji, '😀');
  });

  test('ADR-048: personal backup refuses switching identity while groups exist; old backup adopts a single author', () async {
    final TestHarness oldPhone = TestHarness();
    final TestHarness withGroup = TestHarness();
    final TestHarness freshPhone = TestHarness();
    addTearDown(oldPhone.close);
    addTearDown(withGroup.close);
    addTearDown(freshPhone.close);
    oldPhone.deviceIdentity.androidIdValue = 'old-phone';
    await oldPhone.repo.completeOnboarding(name: 'Алиса', emoji: '🦊', withFamily: false);
    final Product product = await oldPhone.repo.createManualProduct(name: 'Суп');
    await oldPhone.repo.putVerdict(
      productRef: product.ref,
      space: Space.personal,
      value: VerdictValue.buy,
    );
    final ExportBundle backup = await oldPhone.repo.buildPersonalBackupBundle();
    final String oldId = await oldPhone.myId();

    await withGroup.repo.completeOnboarding(name: 'Боб', emoji: '🙂', withFamily: false);
    await withGroup.repo.createGroup(name: 'Своя группа');
    final String groupId = await withGroup.myId();
    await expectLater(
      withGroup.repo.previewImportBundle(backup),
      throwsA(
        isA<ImportFormatException>().having(
          (ImportFormatException e) => e.issue,
          'issue',
          ImportIssue.personalBackupIdentityWithGroups,
        ),
      ),
    );
    await expectLater(
      withGroup.repo.importBundle(backup),
      throwsA(isA<ImportFormatException>()),
    );
    expect(await withGroup.myId(), groupId);
    expect((await withGroup.repo.myProfile())!.name, 'Боб');

    // A legacy personal backup without the explicit profile field still adopts
    // the single stored author id.
    final ExportBundle legacy = backup.copyWith(profile: null);
    await freshPhone.repo.completeOnboarding(name: 'Новое', emoji: '🙂', withFamily: false);
    await freshPhone.repo.importBundle(legacy);
    expect(await freshPhone.myId(), oldId);
    expect((await freshPhone.repo.myProfile())!.name, 'Алиса');
    expect((await freshPhone.repo.watchVerdicts().first).single.authorId, oldId);
  });

  test('ADR-048: personal backup stores the owner profile even with no verdicts', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    h.deviceIdentity.androidIdValue = 'device-a';
    await h.repo.completeOnboarding(name: 'Алиса', emoji: '🦊', withFamily: false);
    final ExportBundle bundle = await h.repo.buildPersonalBackupBundle();
    expect(bundle.exportKind, ExportKind.personalBackup);
    expect(bundle.profile?.id, authorIdFromAndroidId('device-a'));
    expect(bundle.profile?.name, 'Алиса');
    expect(bundle.profile?.emoji, '🦊');
    expect(bundle.authors.single.id, bundle.profile!.id);
    final ExportBundle decoded = decodeExportBundle(encodeExportBundle(bundle));
    expect(decoded.profile?.id, bundle.profile?.id);
    expect(decoded.profile?.name, 'Алиса');
  });
}
