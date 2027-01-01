import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/merge.dart';

const String avatarPng =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

const String gtinA = '04605825007430';

class _RepoHarness {
  _RepoHarness() {
    db = AppDatabase.memory();
    repo = TasteMemoryRepository(db, clock: () => now);
  }

  late final AppDatabase db;
  late final TasteMemoryRepository repo;
  DateTime now = DateTime.utc(2026, 12, 24, 12);

  Future<void> start({String name = 'Me', bool withFamily = false}) async {
    await repo.completeOnboarding(name: name, emoji: '🙂', withFamily: withFamily);
  }

  Future<void> close() => db.close();
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('product editing', () {
    test('updateProduct changes name, brand and photo; keeps ref, verdicts and codes', () async {
      final _RepoHarness h = _RepoHarness();
      addTearDown(h.close);
      await h.start();

      final Product created = await h.repo.createManualProduct(
        name: 'Товар',
        bindCode: '2010003007911',
        bindKind: CodeKind.weight,
      );
      await h.repo.putVerdict(
        productRef: created.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        stars: 4,
        note: 'вкусно',
      );

      final DateTime later = h.now.add(const Duration(minutes: 5));
      h.now = later;
      final Product updated = await h.repo.updateProduct(
        ref: created.ref,
        name: '  Кефир домашний ',
        brand: '  Фермер ',
        photoPath: '/sandbox/photos/keffir.jpg',
      );

      expect(updated.ref, created.ref);
      expect(updated.localId, created.localId);
      expect(updated.name, 'Кефир домашний');
      expect(updated.brand, 'Фермер');
      expect(updated.photoPath, '/sandbox/photos/keffir.jpg');
      expect(updated.updatedAt, later);
      expect(updated.createdAt, created.createdAt);
      expect(await h.repo.lookupProductRef('2010003007911'), created.ref);
      final List<Verdict> verdicts = await h.repo.watchVerdicts().first;
      expect(verdicts.single.note, 'вкусно');
      expect(verdicts.single.stars, 4);

      // Clearing brand and photo with null; empty strings become null.
      final Product cleared = await h.repo.updateProduct(
        ref: created.ref,
        name: 'Кефир',
        brand: '',
        photoPath: null,
      );
      expect(cleared.brand, isNull);
      expect(cleared.photoPath, isNull);
      expect(cleared.name, 'Кефир');

      // Omitted optional fields are kept.
      final Product renamed = await h.repo.updateProduct(ref: created.ref, name: 'Кефир 3%');
      expect(renamed.name, 'Кефир 3%');
      expect(renamed.brand, isNull);
      expect(renamed.photoPath, isNull);
    });

    test('updateProduct rejects empty names and unknown products', () async {
      final _RepoHarness h = _RepoHarness();
      addTearDown(h.close);
      await h.start();
      final Product p = await h.repo.createManualProduct(name: 'Сыр');

      await expectLater(
        h.repo.updateProduct(ref: p.ref, name: '   '),
        throwsArgumentError,
      );
      await expectLater(
        h.repo.updateProduct(ref: 'missing-ref', name: 'Нечто'),
        throwsArgumentError,
      );
    });

    test('user-edited product is never touched by a later OFF arrival (ADR-041)', () async {
      final _RepoHarness h = _RepoHarness();
      addTearDown(h.close);
      await h.start();
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Товар 7430');
      final Product edited = await h.repo.updateProduct(ref: p.ref, name: 'Йогурт из магазина');
      expect(edited.name, 'Йогурт из магазина');
      expect(edited.userEdited, isTrue);

      final DateTime editedAt = edited.updatedAt!;
      h.now = h.now.add(const Duration(minutes: 1));
      await h.repo.applyOffEnrichment(
        ref: p.ref,
        name: 'OFF name',
        brand: 'OFF brand',
        ingredients: 'Молоко',
        imageUrl: 'https://images.off/yogurt.jpg',
        overwriteName: true,
      );
      final Product after = (await h.repo.productByRef(p.ref))!;
      expect(after.name, 'Йогурт из магазина');
      expect(after.brand, isNull);
      expect(after.ingredients, isNull);
      expect(after.imageUrl, isNull);
      expect(after.updatedAt, editedAt);
      expect(after.userEdited, isTrue);
    });

    test('updateProduct edits and clears all characteristics; blank strings become null', () async {
      final _RepoHarness h = _RepoHarness();
      addTearDown(h.close);
      await h.start();
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Товар 7430');
      await h.repo.applyOffEnrichment(
        ref: p.ref,
        name: 'Йогурт',
        brand: 'Бренд',
        ingredients: 'Молоко, закваска',
        allergens: 'молоко',
        quantity: '500 г',
        categories: 'Йогурты',
        manufacturer: 'Ферма',
        origin: 'Россия',
        overwriteName: true,
      );

      final DateTime later = h.now.add(const Duration(minutes: 5));
      h.now = later;
      final Product edited = await h.repo.updateProduct(
        ref: p.ref,
        name: '  Йогурт мой ',
        brand: 'Мой бренд',
        ingredients: '  Молоко, моя закваска ',
        allergens: 'лактоза',
        quantity: '450 г',
        categories: 'Молочное',
        manufacturer: 'Моя ферма',
        origin: 'Тверь',
      );
      expect(edited.name, 'Йогурт мой');
      expect(edited.brand, 'Мой бренд');
      expect(edited.ingredients, 'Молоко, моя закваска');
      expect(edited.allergens, 'лактоза');
      expect(edited.quantity, '450 г');
      expect(edited.categories, 'Молочное');
      expect(edited.manufacturer, 'Моя ферма');
      expect(edited.origin, 'Тверь');
      expect(edited.userEdited, isTrue);
      expect(edited.updatedAt, later);
      expect(edited.ref, p.ref);

      // Omitted fields keep their values; empty/null clears them permanently.
      final Product cleared = await h.repo.updateProduct(
        ref: p.ref,
        name: 'Йогурт мой',
        ingredients: '',
        allergens: null,
        quantity: '   ',
        categories: null,
      );
      expect(cleared.brand, 'Мой бренд');
      expect(cleared.ingredients, isNull);
      expect(cleared.allergens, isNull);
      expect(cleared.quantity, isNull);
      expect(cleared.categories, isNull);
      expect(cleared.manufacturer, 'Моя ферма');
      expect(cleared.origin, 'Тверь');

      // Even a later OFF payload cannot bring the cleared fields back.
      h.now = h.now.add(const Duration(minutes: 5));
      await h.repo.applyOffEnrichment(
        ref: p.ref,
        name: 'OFF name',
        brand: 'OFF brand',
        ingredients: 'Старое молоко',
        allergens: 'молоко',
        quantity: '500 г',
        categories: 'Йогурты',
        overwriteName: true,
      );
      final Product after = (await h.repo.productByRef(p.ref))!;
      expect(after.name, 'Йогурт мой');
      expect(after.brand, 'Мой бренд');
      expect(after.ingredients, isNull);
      expect(after.allergens, isNull);
      expect(after.quantity, isNull);
      expect(after.categories, isNull);
      expect(after.manufacturer, 'Моя ферма');
      expect(after.origin, 'Тверь');
    });

    test('user-edited cleared fields survive sync against an older OFF record (ADR-041)', () async {
      final _RepoHarness a = _RepoHarness();
      final _RepoHarness b = _RepoHarness();
      addTearDown(a.close);
      addTearDown(b.close);
      await a.start();
      await b.start();
      final Product pA = await a.repo.quickAddProduct(gtin14: gtinA, name: 'Товар 7430');
      await a.repo.putVerdict(
        productRef: pA.ref,
        space: Space.personal,
        value: VerdictValue.buy,
      );
      final Product pB = await b.repo.quickAddProduct(gtin14: gtinA, name: 'Товар 7430');
      await b.repo.applyOffEnrichment(
        ref: pB.ref,
        name: 'Йогурт OFF',
        brand: 'OFF',
        ingredients: 'Молоко',
        allergens: 'молоко',
        quantity: '500 г',
        overwriteName: true,
      );
      final ExportBundle oldOff = await b.repo.buildPersonalBackupBundle();

      a.now = a.now.add(const Duration(minutes: 10));
      await a.repo.updateProduct(
        ref: pA.ref,
        name: 'Мой йогурт',
        brand: 'Мой',
        ingredients: 'Только молоко',
        allergens: null,
        quantity: null,
      );
      final ExportBundle edited = await a.repo.buildPersonalBackupBundle();

      await b.repo.importBundle(edited);
      Product synced = (await b.repo.productByRef(pA.ref))!;
      expect(synced.name, 'Мой йогурт');
      expect(synced.brand, 'Мой');
      expect(synced.ingredients, 'Только молоко');
      expect(synced.allergens, isNull);
      expect(synced.quantity, isNull);
      expect(synced.userEdited, isTrue);

      // Importing the older OFF-only record must not restore the cleared fields.
      await b.repo.importBundle(oldOff);
      synced = (await b.repo.productByRef(pA.ref))!;
      expect(synced.name, 'Мой йогурт');
      expect(synced.ingredients, 'Только молоко');
      expect(synced.allergens, isNull);
      expect(synced.quantity, isNull);
      expect(synced.userEdited, isTrue);

      // And OFF enrichment on this device no longer touches the product.
      await b.repo.applyOffEnrichment(
        ref: pA.ref,
        name: 'OFF again',
        brand: 'OFF again',
        ingredients: 'Старое молоко',
        allergens: 'молоко',
        quantity: '500 г',
        overwriteName: true,
      );
      synced = (await b.repo.productByRef(pA.ref))!;
      expect(synced.name, 'Мой йогурт');
      expect(synced.brand, 'Мой');
      expect(synced.ingredients, 'Только молоко');
      expect(synced.allergens, isNull);
      expect(synced.quantity, isNull);
    });
  });

  group('group rename', () {
    test('updateGroupName trims, bumps nameUpdatedAt and keeps group id/key', () async {
      final _RepoHarness h = _RepoHarness();
      addTearDown(h.close);
      await h.start(withFamily: true);
      final GroupManifest created = await h.repo.createGroup(name: 'Друзья');
      final DateTime later = h.now.add(const Duration(minutes: 10));
      h.now = later;

      final GroupManifest renamed = await h.repo.updateGroupProfile(name: '  Одноклассники 11А ');
      expect(renamed.name, 'Одноклассники 11А');
      expect(renamed.groupId, created.groupId);
      expect(renamed.key, created.key);
      expect(renamed.nameUpdatedAt, later);
      expect((await h.repo.readManifest())!.name, 'Одноклассники 11А');

      await expectLater(h.repo.updateGroupProfile(name: '   '), throwsArgumentError);

      final _RepoHarness solo = _RepoHarness();
      addTearDown(solo.close);
      await solo.start();
      await expectLater(solo.repo.updateGroupProfile(name: 'Group'), throwsStateError);
    });

    test('group rename propagates to the same group id; foreign group keeps my name', () async {
      final DateTime t0 = DateTime.utc(2026, 12, 24, 10);
      GroupMember me(String name) => GroupMember(
        id: 'me',
        name: name,
        emoji: '🙂',
        role: MemberRole.owner,
        joinedAt: t0,
      );
      final GroupManifest local = GroupManifest(
        groupId: 'same-group',
        name: 'Старое имя',
        key: 'k',
        members: <GroupMember>[me('Me')],
        nameUpdatedAt: t0,
      );
      final GroupManifest incomingSame = local.copyWith(
        name: 'Новое имя',
        nameUpdatedAt: t0.add(const Duration(minutes: 5)),
      );
      final GroupManifest mergedSame = mergeManifest(local, incomingSame, meId: 'me');
      expect(mergedSame.name, 'Новое имя');
      expect(mergedSame.nameUpdatedAt, incomingSame.nameUpdatedAt);

      // An older incoming name never overrides a newer local rename.
      final GroupManifest kept = mergeManifest(incomingSame, local, meId: 'me');
      expect(kept.name, 'Новое имя');

      // A foreign group merged into mine keeps my id/name/key.
      final GroupManifest foreign = GroupManifest(
        groupId: 'other-group',
        name: 'Чужая',
        key: 'other-key',
        members: <GroupMember>[me('Другой')],
        nameUpdatedAt: t0.add(const Duration(hours: 1)),
      );
      final GroupManifest mergedForeign = mergeManifest(local, foreign, meId: 'me');
      expect(mergedForeign.groupId, 'same-group');
      expect(mergedForeign.name, 'Старое имя');
    });

    test('group export carries the renamed group name', () async {
      final _RepoHarness h = _RepoHarness();
      addTearDown(h.close);
      await h.start(withFamily: true);
      await h.repo.createGroup(name: 'Друзья');
      await h.repo.updateGroupProfile(name: 'Класс');
      final ExportBundle bundle = await h.repo.buildGroupExportBundle();
      expect(bundle.manifest!.name, 'Класс');
      expect(bundle.manifest!.nameUpdatedAt, isNotNull);
      expect(decodeExportBundle(encodeExportBundle(bundle)).manifest!.name, 'Класс');
    });
  });

  group('custom avatar', () {
    test('updateProfile stores avatar and keeps it in profile + group manifest; omitted keeps, null removes', () async {
      final _RepoHarness h = _RepoHarness();
      addTearDown(h.close);
      await h.start(withFamily: true);
      await h.repo.createGroup(name: 'Друзья');

      await h.repo.updateProfile(name: 'Кирилл', emoji: '🧑', avatar: avatarPng);
      AuthorProfile me = (await h.repo.myProfile())!;
      expect(me.avatar, avatarPng);
      expect((await h.repo.readManifest())!.members.single.avatar, avatarPng);

      // Emoji / name change without the avatar parameter keeps the photo.
      await h.repo.updateProfile(name: 'Кирилл', emoji: '😀');
      me = (await h.repo.myProfile())!;
      expect(me.emoji, '😀');
      expect(me.avatar, avatarPng);
      expect((await h.repo.readManifest())!.members.single.avatar, avatarPng);

      // Explicit null removes the photo, emoji becomes the avatar again.
      await h.repo.updateProfile(name: 'Кирилл', emoji: '😀', avatar: null);
      me = (await h.repo.myProfile())!;
      expect(me.avatar, isNull);
      expect((await h.repo.readManifest())!.members.single.avatar, isNull);
    });

    test('avatar travels in group export and personal backup and is adopted on import', () async {
      final _RepoHarness alice = _RepoHarness();
      addTearDown(alice.close);
      await alice.start(name: 'Алиса', withFamily: true);
      await alice.repo.createGroup(name: 'Одноклассники');
      await alice.repo.updateProfile(name: 'Алиса', emoji: '👩', avatar: avatarPng);
      final Product p = await alice.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      await alice.repo.putVerdict(
        productRef: p.ref,
        space: Space.group,
        value: VerdictValue.buy,
      );

      final ExportBundle groupBundle = await alice.repo.buildGroupExportBundle();
      expect(groupBundle.manifest!.members.single.avatar, avatarPng);
      expect(groupBundle.authors.single.avatar, avatarPng);
      // Round-trips through open JSON and passes validation.
      final ExportBundle decoded = decodeExportBundle(encodeExportBundle(groupBundle));
      expect(decoded.manifest!.members.single.avatar, avatarPng);
      expect(decoded.authors.single.avatar, avatarPng);

      await alice.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.neutral,
      );
      final ExportBundle backup = await alice.repo.buildPersonalBackupBundle();
      expect(backup.authors.single.avatar, avatarPng);

      final _RepoHarness bob = _RepoHarness();
      addTearDown(bob.close);
      await bob.start(name: 'Боб', withFamily: false);
      await bob.repo.importBundle(groupBundle);

      final GroupManifest adopted = (await bob.repo.readManifest())!;
      final GroupMember aliceMember = adopted.members.singleWhere((GroupMember m) => m.name == 'Алиса');
      expect(aliceMember.avatar, avatarPng);
      final List<AuthorProfile> authors = await bob.repo.watchAuthors().first;
      final AuthorProfile aliceAuthor = authors.singleWhere((AuthorProfile a) => a.name == 'Алиса');
      expect(aliceAuthor.avatar, avatarPng);

      // An incoming avatar update replaces the old one on merge.
      final GroupMember oldMember = GroupMember(
        id: aliceMember.id,
        name: aliceMember.name,
        emoji: aliceMember.emoji,
        avatar: 'data:image/png;base64,OLD',
        role: MemberRole.editor,
        joinedAt: aliceMember.joinedAt,
      );
      expect(mergeMember(oldMember, aliceMember).avatar, avatarPng);
      expect(mergeMember(oldMember, oldMember.copyWith(avatar: null)).avatar, 'data:image/png;base64,OLD');
    });
  });

  group('group profile avatar & emoji', () {
    test('updateGroupProfile stores emoji and avatar; omitted keeps, null removes', () async {
      final _RepoHarness h = _RepoHarness();
      addTearDown(h.close);
      await h.start(withFamily: true);
      final GroupManifest created = await h.repo.createGroup(name: 'Друзья');
      expect(created.emoji, kDefaultGroupEmoji);
      expect(created.avatar, isNull);
      expect(created.profileUpdatedAt, h.now);

      final DateTime later = h.now.add(const Duration(minutes: 5));
      h.now = later;
      final GroupManifest withPhoto = await h.repo.updateGroupProfile(
        name: 'Друзья 2',
        emoji: '🎉',
        avatar: avatarPng,
      );
      expect(withPhoto.name, 'Друзья 2');
      expect(withPhoto.emoji, '🎉');
      expect(withPhoto.avatar, avatarPng);
      expect(withPhoto.groupId, created.groupId);
      expect(withPhoto.key, created.key);
      expect(withPhoto.nameUpdatedAt, later);
      expect(withPhoto.profileUpdatedAt, later);

      // Emoji-only change keeps the avatar; name is omitted -> unchanged.
      final DateTime later2 = later.add(const Duration(minutes: 5));
      h.now = later2;
      final GroupManifest emojiOnly = await h.repo.updateGroupProfile(emoji: '🏠');
      expect(emojiOnly.emoji, '🏠');
      expect(emojiOnly.avatar, avatarPng);
      expect(emojiOnly.name, 'Друзья 2');
      expect(emojiOnly.nameUpdatedAt, later);
      expect(emojiOnly.profileUpdatedAt, later2);

      // Explicit null removes the photo; emoji fallback stays.
      final GroupManifest removed = await h.repo.updateGroupProfile(avatar: null);
      expect(removed.avatar, isNull);
      expect(removed.emoji, '🏠');
      expect((await h.repo.readManifest())!.avatar, isNull);
      expect((await h.repo.readManifest())!.emoji, '🏠');
    });

    test('old manifests without emoji/avatar/profile_updated_at load defaults', () {
      final GroupManifest old = GroupManifest.fromJson(<String, dynamic>{
        'group_id': 'g1',
        'name': 'Старая',
        'key': 'k',
        'members': <Object?>[],
        'name_updated_at': DateTime.utc(2026, 12, 20).toIso8601String(),
        'schema_version': kSchemaVersion,
      });
      expect(old.emoji, kDefaultGroupEmoji);
      expect(old.avatar, isNull);
      expect(old.profileUpdatedAt, isNull);
    });

    test('group avatar and emoji travel in export/import and merge by profile_updated_at', () async {
      final DateTime t0 = DateTime.utc(2026, 12, 24, 10);
      GroupMember me() => GroupMember(
        id: 'me',
        name: 'Me',
        emoji: '🙂',
        role: MemberRole.owner,
        joinedAt: t0,
      );
      final GroupManifest local = GroupManifest(
        groupId: 'same',
        name: 'Семья',
        key: 'k',
        emoji: '👥',
        members: <GroupMember>[me()],
        nameUpdatedAt: t0,
        profileUpdatedAt: t0,
      );
      final GroupManifest incoming = local.copyWith(
        emoji: '🎉',
        avatar: avatarPng,
        profileUpdatedAt: t0.add(const Duration(minutes: 5)),
      );
      final GroupManifest merged = mergeManifest(local, incoming, meId: 'me');
      expect(merged.emoji, '🎉');
      expect(merged.avatar, avatarPng);
      final GroupManifest reverse = mergeManifest(incoming, local, meId: 'me');
      expect(reverse.emoji, '🎉');
      expect(reverse.avatar, avatarPng);
      // Clearing with a newer timestamp also propagates symmetrically.
      final GroupManifest cleared = incoming.copyWith(
        avatar: null,
        profileUpdatedAt: t0.add(const Duration(minutes: 10)),
      );
      expect(mergeManifest(incoming, cleared, meId: 'me').avatar, isNull);
      expect(mergeManifest(cleared, incoming, meId: 'me').avatar, isNull);
      // Foreign group merge keeps my group profile.
      final GroupManifest foreign = GroupManifest(
        groupId: 'other',
        name: 'Чужая',
        key: 'other',
        emoji: '🚀',
        avatar: avatarPng,
        members: <GroupMember>[me()],
        profileUpdatedAt: t0.add(const Duration(hours: 1)),
      );
      final GroupManifest foreignMerged = mergeManifest(local, foreign, meId: 'me');
      expect(foreignMerged.groupId, 'same');
      expect(foreignMerged.emoji, '👥');
      expect(foreignMerged.avatar, isNull);

      final _RepoHarness alice = _RepoHarness();
      addTearDown(alice.close);
      await alice.start(name: 'Алиса', withFamily: true);
      await alice.repo.createGroup(name: 'Одноклассники');
      await alice.repo.updateGroupProfile(emoji: '🎉', avatar: avatarPng);
      final Product p = await alice.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      await alice.repo.putVerdict(
        productRef: p.ref,
        space: Space.group,
        value: VerdictValue.buy,
      );
      final ExportBundle bundle = await alice.repo.buildGroupExportBundle();
      expect(bundle.manifest!.emoji, '🎉');
      expect(bundle.manifest!.avatar, avatarPng);
      final ExportBundle decoded = decodeExportBundle(encodeExportBundle(bundle));
      expect(decoded.manifest!.emoji, '🎉');
      expect(decoded.manifest!.avatar, avatarPng);

      final _RepoHarness bob = _RepoHarness();
      addTearDown(bob.close);
      await bob.start(name: 'Боб');
      await bob.repo.importBundle(bundle);
      final GroupManifest adopted = (await bob.repo.readManifest())!;
      expect(adopted.emoji, '🎉');
      expect(adopted.avatar, avatarPng);
    });
  });
}
