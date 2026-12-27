import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/features/catalog/domain/catalog_view.dart';

import '../support/fixtures.dart';

class Harness {
  Harness() {
    db = AppDatabase.memory();
    repo = TasteMemoryRepository(db, clock: () => now);
  }

  late final AppDatabase db;
  late final TasteMemoryRepository repo;
  DateTime now = DateTime.utc(2026, 12, 24, 12);

  void advance(Duration d) => now = now.add(d);

  Future<Harness> start({
    String name = 'Я',
    String emoji = '🙂',
    bool withFamily = false,
  }) async {
    await repo.completeOnboarding(name: name, emoji: emoji, withFamily: withFamily);
    return this;
  }

  Future<void> close() => db.close();
}

const String gtinA = '04605825007430';
const String gtinB = '04607003121549';

ExportBundle bundle({
  required GroupManifest manifest,
  required List<AuthorProfile> authors,
  required List<Product> products,
  List<Verdict> verdicts = const <Verdict>[],
  List<CodeAlias> aliases = const <CodeAlias>[],
  ExportKind kind = ExportKind.group,
  DateTime? exportedAt,
}) => ExportBundle(
  exportedAt: exportedAt ?? t0,
  exportKind: kind,
  manifest: manifest,
  authors: authors,
  products: products,
  aliases: aliases,
  verdicts: verdicts,
);

Future<String> dumpVerdicts(TasteMemoryRepository repo) async {
  final List<Verdict> list = await repo.watchVerdicts().first;
  final List<String> lines = list
      .map((Verdict v) => '${verdictKey(v.authorId, v.productRef, v.space)}=${canonicalJson(v.toJson())}')
      .toList()
    ..sort();
  return lines.join('\n');
}

Future<String> dumpProductsAndAliases(TasteMemoryRepository repo) async {
  final List<Product> products = await repo.watchProducts().first;
  final List<CodeAlias> aliases = await repo.watchAliases().first;
  final List<String> p = products.map((Product x) => '${x.ref}=${canonicalJson(x.toJson())}').toList()..sort();
  final List<String> a = aliases.map((CodeAlias x) => '${x.code}=${canonicalJson(x.toJson())}').toList()..sort();
  return '${p.join('\n')}\n--\n${a.join('\n')}';
}

void main() {
  setUpAll(() {
    // Several in-memory databases are opened per test on purpose.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('profile, settings, onboarding', () {
    test('onboarding stores profile and sensible defaults', () async {
      final Harness h = Harness();
      addTearDown(h.close);

      expect(await h.repo.isOnboarded(), isFalse);
      final AuthorProfile me = await h.repo.completeOnboarding(
        name: '  Кирилл ',
        emoji: '🧑',
        withFamily: false,
      );

      expect(me.name, 'Кирилл');
      expect(me.emoji, '🧑');
      expect(await h.repo.isOnboarded(), isTrue);
      expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'personal');
      expect(await h.repo.getSetting(SettingKeys.reminderEnabled), '1');
      expect(await h.repo.getSetting(SettingKeys.reminderStartMinute), '1140');
      expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '1260');
      expect((await h.repo.myProfile())!.id, me.id);
    });

    test('blank name falls back to "Я"; family start sets default space group', () async {
      final Harness h = Harness();
      addTearDown(h.close);

      final AuthorProfile me = await h.repo.completeOnboarding(
        name: '   ',
        emoji: '🙂',
        withFamily: true,
      );
      expect(me.name, 'Я');
      expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'group');
    });

    test('updateProfile also updates my member entry in the group manifest', () async {
      final Harness h = await Harness().start(name: 'Я', emoji: '🙂', withFamily: true);
      addTearDown(h.close);
      await h.repo.createGroup(name: 'Семья');

      await h.repo.updateProfile(name: 'Кирилл', emoji: '🧑');

      final GroupManifest manifest = (await h.repo.readManifest())!;
      final GroupMember me = manifest.members.single;
      expect(me.name, 'Кирилл');
      expect(me.emoji, '🧑');
      expect(me.role, MemberRole.owner);
      expect((await h.repo.myProfile())!.name, 'Кирилл');
    });

    test('createGroup is idempotent and produces an owner manifest with a random key', () async {
      final Harness h = await Harness().start(withFamily: true);
      addTearDown(h.close);

      final GroupManifest first = await h.repo.createGroup(name: ' Моя семья ');
      final GroupManifest second = await h.repo.createGroup(name: 'Другое имя');

      expect(second.groupId, first.groupId);
      expect(first.name, 'Моя семья');
      expect(first.key, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(first.members.single.role, MemberRole.owner);
      expect(first.members.single.id, (await h.repo.myProfile())!.id);
      expect((await h.repo.readManifest())!.groupId, first.groupId);
    });
  });

  group('verdicts: one tap, tombstones, resurrection, queue', () {
    test('put / delete (tombstone) / re-add keeps a monotonic version', () async {
      final Harness h = await Harness().start();
      addTearDown(h.close);
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');

      final Verdict v1 = await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        stars: 4,
        note: 'вкусный',
      );
      // ADR-048: new verdict versions start at the epoch-ms floor set at
      // onboarding, then grow by +1.
      final int floor = DateTime.utc(2026, 12, 24, 12).millisecondsSinceEpoch;
      expect(v1.version, floor);
      expect(v1.authorId, (await h.repo.myProfile())!.id);
      expect(v1.deleted, isFalse);

      h.advance(const Duration(minutes: 1));
      final Verdict v2 = await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        stars: 5,
        note: 'очень вкусный',
      );
      expect(v2.version, floor + 1);
      expect(v2.stars, 5);

      h.advance(const Duration(minutes: 1));
      await h.repo.deleteVerdict(productRef: p.ref, space: Space.personal);
      Verdict row = (await h.repo.watchVerdicts().first).single;
      expect(row.deleted, isTrue);
      expect(row.version, floor + 2);
      expect(row.value, VerdictValue.buy); // tombstone keeps the last value

      // A second delete is a no-op.
      await h.repo.deleteVerdict(productRef: p.ref, space: Space.personal);
      row = (await h.repo.watchVerdicts().first).single;
      expect(row.version, floor + 2);

      // Re-adding resurrects the row with the next version, not version 1.
      h.advance(const Duration(minutes: 1));
      final Verdict v4 = await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.never,
        note: 'передумал',
      );
      expect(v4.version, floor + 3);
      expect(v4.deleted, isFalse);
      row = (await h.repo.watchVerdicts().first).single;
      expect(row.deleted, isFalse);
      expect(row.value, VerdictValue.never);
      expect(row.note, 'передумал');
    });

    test('putVerdict validates stars and writes only as the current profile', () async {
      final Harness h = await Harness().start(name: 'Я');
      addTearDown(h.close);
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');

      expect(
        () => h.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.buy, stars: 0),
        throwsArgumentError,
      );
      expect(
        () => h.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.buy, stars: 6),
        throwsArgumentError,
      );

      final Verdict v = await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.buy,
      );
      expect(v.authorId, (await h.repo.myProfile())!.id);
      expect(v.stars, isNull);
    });

    test('a verdict removes the product from the try queue; adding it again re-queues', () async {
      final Harness h = await Harness().start();
      addTearDown(h.close);
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');

      await h.repo.addTryItem(p.ref);
      await h.repo.addTryItem(p.ref); // idempotent
      expect((await h.repo.watchTryItems().first).single.status, TryStatus.pending);

      await h.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.neutral);
      expect((await h.repo.watchTryItems().first).single.status, TryStatus.done);

      await h.repo.addTryItem(p.ref);
      expect((await h.repo.watchTryItems().first).single.status, TryStatus.pending);

      await h.repo.removeTryItem(p.ref);
      expect(await h.repo.watchTryItems().first, isEmpty);
    });

    test('lock moves my group verdict to personal and leaves a group tombstone', () async {
      final Harness h = await Harness().start(withFamily: true);
      addTearDown(h.close);
      await h.repo.createGroup(name: 'Семья');
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');

      await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.neutral,
        note: 'старая личная заметка',
      );
      await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.group,
        value: VerdictValue.buy,
        stars: 5,
        note: 'клубничный',
      );

      expect(await h.repo.lockVerdictToPersonal(productRef: p.ref), isTrue);

      final List<Verdict> all = await h.repo.watchVerdicts().first;
      final Verdict personal = all.singleWhere((Verdict v) => v.space == Space.personal);
      final Verdict group = all.singleWhere((Verdict v) => v.space == Space.group);
      expect(personal.deleted, isFalse);
      expect(personal.value, VerdictValue.buy);
      expect(personal.stars, 5);
      expect(personal.note, 'клубничный');
      final int floor = h.now.millisecondsSinceEpoch;
      expect(personal.version, floor + 1);
      expect(group.deleted, isTrue);
      expect(group.version, floor + 1);
      expect(await h.repo.getSetting(SettingKeys.lockWarned), '1');

      // Nothing left to lock.
      expect(await h.repo.lockVerdictToPersonal(productRef: p.ref), isFalse);
    });

    test('lock without a group verdict changes nothing', () async {
      final Harness h = await Harness().start();
      addTearDown(h.close);
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      await h.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.buy);

      expect(await h.repo.lockVerdictToPersonal(productRef: p.ref), isFalse);
      expect(await h.repo.getSetting(SettingKeys.lockWarned), isNull);
      expect((await h.repo.watchVerdicts().first).single.deleted, isFalse);
    });
  });

  group('catalog lookups and aliases', () {
    test('weight codes resolve only through an explicit binding (D5)', () async {
      final Harness h = await Harness().start();
      addTearDown(h.close);
      final Product p = await h.repo.createManualProduct(name: 'Бананы');

      expect(await h.repo.lookupProductRef('2010003007911'), isNull);
      await h.repo.bindCode(code: '2010003007911', productRef: p.ref, kind: CodeKind.weight);
      expect(await h.repo.lookupProductRef('2010003007911'), p.ref);
      expect((await h.repo.aliasByCode('2010003007911'))!.kind, CodeKind.weight);
    });

    test('manual products have a UUID key and no GTIN; barcoded products are keyed by GTIN', () async {
      final Harness h = await Harness().start();
      addTearDown(h.close);

      final Product manual = await h.repo.createManualProduct(name: 'Домашний хлеб');
      expect(manual.gtin, isNull);
      expect(manual.ref, manual.localId);
      expect(manual.localId, matches(RegExp(r'^[0-9a-f-]{36}$')));
      expect(manual.source, ProductSource.manual);

      final Product barcoded = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      expect(barcoded.ref, gtinA);
      expect(barcoded.localId, isNot(gtinA));
      expect(barcoded.source, ProductSource.off);

      expect(
        () => h.repo.quickAddProduct(gtin14: '123', name: 'Плохой'),
        throwsArgumentError,
      );
      // Quick add of a known GTIN returns the existing product.
      expect((await h.repo.quickAddProduct(gtin14: gtinA, name: 'Другое имя')).ref, gtinA);
      expect((await h.repo.productByRef(gtinA))!.name, 'Йогурт');
    });

    test('applyOffEnrichment fills brand/image and optionally the name, never clobbers a photo', () async {
      final Harness h = await Harness().start();
      addTearDown(h.close);
      final Product p = await h.repo.quickAddProduct(
        gtin14: gtinA,
        name: 'Товар 4605825007430',
        photoPath: '/photos/local.jpg',
      );

      await h.repo.applyOffEnrichment(
        ref: p.ref,
        name: 'Йогурт клубничный',
        brand: 'Бренд',
        imageUrl: 'https://images.off/yogurt.jpg',
        ingredients: 'Молоко, закваска',
        allergens: 'молоко',
        quantity: '500 г',
        categories: 'Йогурты',
        manufacturer: 'Молочная ферма',
        origin: 'Россия, Москва',
        overwriteName: true,
      );
      Product updated = (await h.repo.productByRef(p.ref))!;
      expect(updated.name, 'Йогурт клубничный');
      expect(updated.brand, 'Бренд');
      expect(updated.imageUrl, 'https://images.off/yogurt.jpg');
      expect(updated.ingredients, 'Молоко, закваска');
      expect(updated.allergens, 'молоко');
      expect(updated.quantity, '500 г');
      expect(updated.categories, 'Йогурты');
      expect(updated.manufacturer, 'Молочная ферма');
      expect(updated.origin, 'Россия, Москва');
      expect(updated.photoPath, '/photos/local.jpg');

      // Without overwriteName the user's name is kept; empty incoming details
      // never erase the already fetched ones.
      await h.repo.applyOffEnrichment(
        ref: p.ref,
        name: 'Другое имя из OFF',
        brand: 'Другой бренд',
        ingredients: '  ',
        quantity: null,
        overwriteName: false,
      );
      updated = (await h.repo.productByRef(p.ref))!;
      expect(updated.name, 'Йогурт клубничный');
      expect(updated.brand, 'Другой бренд');
      expect(updated.ingredients, 'Молоко, закваска');
      expect(updated.quantity, '500 г');
      expect(updated.origin, 'Россия, Москва');
    });
  });

  group('D4: merge of manual duplicates', () {
    test('preserves verdicts of all authors, aliases and the try queue', () async {
      final Harness h = await Harness().start(name: 'Я', withFamily: true);
      addTearDown(h.close);
      final GroupManifest group = await h.repo.createGroup(name: 'Семья');
      final Product keep = await h.repo.createManualProduct(name: 'Хлеб бородинский');
      final Product drop = await h.repo.createManualProduct(name: 'Бородинский хлеб');

      // My verdicts: personal on keep, group on drop.
      await h.repo.putVerdict(productRef: keep.ref, space: Space.personal, value: VerdictValue.buy, stars: 5);
      await h.repo.putVerdict(productRef: drop.ref, space: Space.group, value: VerdictValue.buy, note: 'вкусный');

      // Bob's group verdict on drop arrives by import.
      final GroupManifest withBob = group.copyWith(
        members: <GroupMember>[...group.members, member('bob', name: 'Боб', role: MemberRole.editor)],
      );
      await h.repo.setSetting(
        SettingKeys.groupManifests,
        jsonEncode(<String, Object>{withBob.groupId: withBob.toJson()}),
      );
      final ExportBundle bobBundle = bundle(
        manifest: withBob,
        authors: <AuthorProfile>[
          AuthorProfile(id: (await h.repo.myProfile())!.id, name: 'Я'),
          author('bob', name: 'Боб'),
        ],
        products: <Product>[(await h.repo.productByRef(drop.ref))!],
        verdicts: <Verdict>[verdict(author: 'bob', productRef: drop.ref, value: VerdictValue.never, version: 1)],
      );
      await h.repo.importBundle(bobBundle);

      await h.repo.bindCode(code: '2010003007911', productRef: drop.ref, kind: CodeKind.weight);
      await h.repo.addTryItem(drop.ref);

      final Product merged = await h.repo.mergeProducts(keepRef: keep.ref, dropRef: drop.ref);
      expect(merged.ref, keep.ref);
      expect(await h.repo.productByRef(drop.ref), isNull);

      final List<Verdict> verdicts = await h.repo.watchVerdicts().first;
      expect(verdicts, hasLength(3));
      expect(
        verdicts.singleWhere((Verdict v) => v.space == Space.personal).productRef,
        keep.ref,
      );
      final Verdict mineGroup = verdicts.singleWhere(
        (Verdict v) => v.space == Space.group && v.authorId != 'bob',
      );
      expect(mineGroup.productRef, keep.ref);
      expect(mineGroup.note, 'вкусный');
      final Verdict bob = verdicts.singleWhere((Verdict v) => v.authorId == 'bob');
      expect(bob.productRef, keep.ref);
      expect(bob.value, VerdictValue.never);

      expect(await h.repo.lookupProductRef('2010003007911'), keep.ref);
      expect((await h.repo.watchTryItems().first).single.productRef, keep.ref);
    });

    test('when the same author has verdicts on both duplicates, the higher version wins', () async {
      final Harness h = await Harness().start();
      addTearDown(h.close);
      final Product keep = await h.repo.createManualProduct(name: 'Творог');
      final Product drop = await h.repo.createManualProduct(name: 'Творог зернёный');

      await h.repo.putVerdict(productRef: keep.ref, space: Space.personal, value: VerdictValue.buy);
      h.advance(const Duration(minutes: 1));
      await h.repo.putVerdict(productRef: drop.ref, space: Space.personal, value: VerdictValue.never);
      h.advance(const Duration(minutes: 1));
      final Verdict dropFinal = await h.repo.putVerdict(
        productRef: drop.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        stars: 4,
      );

      await h.repo.mergeProducts(keepRef: keep.ref, dropRef: drop.ref);

      final Verdict merged = (await h.repo.watchVerdicts().first).single;
      expect(merged.productRef, keep.ref);
      expect(merged.value, VerdictValue.buy);
      expect(merged.stars, 4);
      expect(merged.version, dropFinal.version);
    });

    test('refuses unknown products, self-merge and products with GTIN', () async {
      final Harness h = await Harness().start();
      addTearDown(h.close);
      final Product manual = await h.repo.createManualProduct(name: 'Ручной');
      final Product gtin = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');

      expect(() => h.repo.mergeProducts(keepRef: manual.ref, dropRef: manual.ref), throwsArgumentError);
      expect(() => h.repo.mergeProducts(keepRef: manual.ref, dropRef: 'missing'), throwsArgumentError);
      expect(() => h.repo.mergeProducts(keepRef: manual.ref, dropRef: gtin.ref), throwsArgumentError);
    });
  });

  group('invariant 2: personal data never leaves in a group export', () {
    test('group bundle contains only group verdicts and products referenced by them', () async {
      final Harness h = await Harness().start(withFamily: true);
      addTearDown(h.close);
      await h.repo.createGroup(name: 'Семья');

      final Product shared = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      // Personal-only cards are created in Personal, not in the active group:
      // an explicit group origin would make an unrated card a group card
      // (ADR-077).
      await h.repo.setActiveSpace(Space.personal);
      final Product secret = await h.repo.createManualProduct(name: 'Секретный домашний рецепт');
      final Product personalOnly = await h.repo.quickAddProduct(gtin14: gtinB, name: 'Личный кефир');

      await h.repo.putVerdict(
        productRef: shared.ref,
        space: Space.group,
        value: VerdictValue.buy,
        note: 'семейная заметка',
      );
      await h.repo.bindCode(code: '2010003007911', productRef: shared.ref, kind: CodeKind.weight);
      // Personal verdicts on the same product and on personal-only products.
      await h.repo.putVerdict(
        productRef: shared.ref,
        space: Space.personal,
        value: VerdictValue.never,
        note: 'ЛИЧНЫЙ-СЕКРЕТ-1',
      );
      await h.repo.putVerdict(
        productRef: personalOnly.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        note: 'ЛИЧНЫЙ-СЕКРЕТ-2',
      );
      await h.repo.bindCode(code: '2010001896913', productRef: personalOnly.ref, kind: CodeKind.weight);
      await h.repo.putVerdict(
        productRef: secret.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        note: 'ЛИЧНЫЙ-СЕКРЕТ-3',
      );

      final ExportBundle groupBundle = await h.repo.buildGroupExportBundle();
      final String groupJson = encodeExportBundle(groupBundle);

      expect(groupBundle.exportKind, ExportKind.group);
      expect(groupBundle.verdicts, hasLength(1));
      expect(groupBundle.verdicts.single.space, Space.group);
      expect(groupBundle.verdicts.single.note, 'семейная заметка');
      expect(groupBundle.products.map((Product p) => p.ref), <String>[shared.ref]);
      expect(groupBundle.aliases.map((CodeAlias a) => a.code), <String>['2010003007911']);
      // No personal note, no personal-only product or alias anywhere in the file.
      expect(groupJson, isNot(contains('ЛИЧНЫЙ-СЕКРЕТ')));
      expect(groupJson, isNot(contains('Секретный домашний рецепт')));
      expect(groupJson, isNot(contains('Личный кефир')));
      expect(groupJson, isNot(contains(gtinB)));
      expect(groupJson, isNot(contains('2010001896913')));
      expect(groupJson, isNot(contains('"space": "personal"')));
      // And the bundle passes the strict file validation (no personal rows).
      decodeExportBundle(groupJson);

      // Personal backup is the only export that carries personal data.
      final ExportBundle backup = await h.repo.buildPersonalBackupBundle();
      expect(backup.exportKind, ExportKind.personalBackup);
      expect(backup.manifest, isNull);
      expect(backup.verdicts.every((Verdict v) => v.space == Space.personal), isTrue);
      expect(backup.verdicts, hasLength(3));
      expect(encodeExportBundle(backup), contains('ЛИЧНЫЙ-СЕКРЕТ-1'));
      decodeExportBundle(encodeExportBundle(backup));
    });
  });

  group('import: "подарок базы"', () {
    test('leave and rejoin propagate between devices via membership_updated_at', () async {
      final Harness alice = await Harness().start(name: 'Алиса', withFamily: true);
      final Harness bob = await Harness().start(name: 'Боб', withFamily: true);
      addTearDown(alice.close);
      addTearDown(bob.close);
      final GroupManifest group = await alice.repo.createGroup(name: 'Семья');
      await bob.repo.joinGroup(Invite.fromManifest(group));
      await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
      final String bobId = (await bob.repo.myProfile())!.id;

      // Bob leaves; Alice learns the badge on the next bundle merge, and
      // Bob's own stale pull of Alice's older active manifest keeps him left.
      bob.advance(const Duration(minutes: 1));
      await bob.repo.leaveGroup();
      await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
      expect((await alice.repo.readManifest())!.memberById(bobId)!.leftAt, isNotNull);
      await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());
      expect((await bob.repo.readManifest())!.memberById(bobId)!.leftAt, isNotNull);

      // Bob rejoins later; the newer active record wins on both devices.
      bob.advance(const Duration(minutes: 1));
      await bob.repo.rejoinGroup();
      await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
      expect((await alice.repo.readManifest())!.memberById(bobId)!.leftAt, isNull);
      await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());
      expect((await bob.repo.readManifest())!.memberById(bobId)!.leftAt, isNull);
    });

    test('owner removes a member with all their group verdicts; stale bundles cannot resurrect them', () async {
      final Harness alice = await Harness().start(name: 'Алиса', withFamily: true);
      final Harness bob = await Harness().start(name: 'Боб', withFamily: true);
      addTearDown(alice.close);
      addTearDown(bob.close);
      final GroupManifest group = await alice.repo.createGroup(name: 'Семья');
      final Invite invite = Invite.fromManifest(group);
      await bob.repo.joinGroup(invite);
      final String bobId = (await bob.repo.myProfile())!.id;

      final Product p = await bob.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      bob.advance(const Duration(minutes: 1));
      await bob.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy);
      await bob.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.never);
      final ExportBundle staleBobBundle = await bob.repo.buildAuthorExportBundle();
      await alice.repo.importBundle(staleBobBundle);
      expect(
        (await alice.repo.watchVerdicts().first)
            .any((Verdict v) => v.authorId == bobId && v.space == Space.group && !v.deleted),
        isTrue,
      );

      // Non-owner cannot remove; owner cannot remove self/owner.
      await expectLater(bob.repo.removeMember(memberId: (await alice.repo.myProfile())!.id), throwsStateError);
      final String aliceId = (await alice.repo.myProfile())!.id;
      await expectLater(alice.repo.removeMember(memberId: aliceId), throwsStateError);

      // Owner removes Bob: hidden tombstone, Bob's group verdicts gone, personal untouched.
      alice.advance(const Duration(minutes: 2));
      final GroupManifest afterRemove = await alice.repo.removeMember(memberId: bobId);
      expect(afterRemove.memberById(bobId)!.removedAt, isNotNull);
      expect(afterRemove.memberById(bobId)!.leftAt, isNotNull);
      expect(afterRemove.visibleMemberCount, 1);
      expect(
        (await alice.repo.watchVerdicts().first)
            .any((Verdict v) => v.authorId == bobId && v.space == Space.group),
        isFalse,
      );
      final ExportBundle aliceBundle = await alice.repo.buildGroupExportBundle();
      expect(aliceBundle.manifest!.memberById(bobId)!.removedAt, isNotNull);
      expect(aliceBundle.verdicts.any((Verdict v) => v.authorId == bobId), isFalse);

      // Stale pre-removal bundle cannot re-add Bob or his verdicts.
      await alice.repo.importBundle(staleBobBundle);
      expect((await alice.repo.readManifest())!.memberById(bobId)!.removedAt, isNotNull);
      expect(
        (await alice.repo.watchVerdicts().first)
            .any((Verdict v) => v.authorId == bobId && v.space == Space.group),
        isFalse,
      );

      // Bob's device learns the removal: group verdicts deleted, personal kept,
      // read-only and cannot rejoin/join with the old invite.
      await bob.repo.importBundle(aliceBundle);
      expect((await bob.repo.readManifest())!.memberById(bobId)!.removedAt, isNotNull);
      final List<Verdict> bobVerdicts = await bob.repo.watchVerdicts().first;
      expect(
        bobVerdicts.any((Verdict v) => v.authorId == bobId && v.space == Space.group),
        isFalse,
      );
      expect(
        bobVerdicts.any((Verdict v) => v.authorId == bobId && v.space == Space.personal && !v.deleted),
        isTrue,
      );
      await expectLater(bob.repo.rejoinGroup(), throwsStateError);
      await expectLater(bob.repo.joinGroup(invite), throwsStateError);
      await expectLater(
        bob.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy),
        throwsStateError,
      );
    });

    test('two authors merge offline edits; re-import is idempotent', () async {
      final Harness alice = await Harness().start(name: 'Алиса', withFamily: true);
      final Harness bob = await Harness().start(name: 'Боб', withFamily: true);
      addTearDown(alice.close);
      addTearDown(bob.close);
      await alice.repo.createGroup(name: 'Семья Алисы');
      await bob.repo.createGroup(name: 'Семья Боба');

      final Product pA = await alice.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      final Product pB = await bob.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт клубничный');
      await alice.repo.putVerdict(
        productRef: pA.ref,
        space: Space.group,
        value: VerdictValue.buy,
        stars: 5,
        note: 'Алиса: вкусно',
      );
      await bob.repo.putVerdict(
        productRef: pB.ref,
        space: Space.group,
        value: VerdictValue.never,
        note: 'Боб: приторный',
      );

      final ExportBundle aliceBundle = await alice.repo.buildGroupExportBundle();
      final ExportBundle bobBundle = await bob.repo.buildGroupExportBundle();

      // Alice imports Bob's file, Bob imports Alice's — both see both opinions.
      await alice.repo.importBundle(bobBundle);
      await bob.repo.importBundle(aliceBundle);

      for (final Harness h in <Harness>[alice, bob]) {
        final List<Verdict> verdicts = (await h.repo.watchVerdicts().first)
            .where((Verdict v) => v.space == Space.group)
            .toList();
        expect(verdicts, hasLength(2));
        expect(
          verdicts.map((Verdict v) => v.value).toSet(),
          <VerdictValue>{VerdictValue.buy, VerdictValue.never},
        );
      }

      // Alice's group stays hers; Bob is added as editor, not owner.
      final GroupManifest aliceManifest = (await alice.repo.readManifest())!;
      expect(aliceManifest.name, 'Семья Алисы');
      final GroupMember aliceMe = aliceManifest.members.singleWhere((GroupMember m) => m.name == 'Алиса');
      final GroupMember bobMember = aliceManifest.members.singleWhere((GroupMember m) => m.name == 'Боб');
      expect(aliceMe.role, MemberRole.owner);
      expect(bobMember.role, MemberRole.editor);

      // Product metadata merged by GTIN (single product, one card).
      final List<Product> products = await alice.repo.watchProducts().first;
      expect(products.where((Product p) => p.gtin == gtinA), hasLength(1));

      // Bob's data arrived now → per-group freshness is set for Bob, not for me.
      final List<AuthorProfile> authors = await alice.repo.watchAuthors().first;
      final AuthorProfile bobProfile = authors.singleWhere((AuthorProfile a) => a.id == bobMember.id);
      expect(bobProfile.name, 'Боб');
      final Map<String, Map<String, DateTime>> freshness =
          await alice.repo.watchGroupFreshness().first;
      expect(freshness[aliceManifest.groupId]?[bobMember.id], alice.now);
      final AuthorProfile meProfile = authors.singleWhere((AuthorProfile a) => a.name == 'Алиса');
      expect(freshness[aliceManifest.groupId]?.containsKey(meProfile.id), isFalse);

      // Re-importing the same bundle changes nothing (idempotent).
      final String before = await dumpVerdicts(alice.repo);
      final ImportResult again = await alice.repo.importBundle(bobBundle);
      expect(again.verdictsAdded, 0);
      expect(again.verdictsUpdated, 0);
      expect(again.productsAdded, 0);
      expect(again.productsUpdated, 0);
      expect(again.authorsAdded, 0);
      expect(again.aliasesChanged, 0);
      expect(await dumpVerdicts(alice.repo), before);
    });

    test('higher version wins, tombstone propagates, resurrection works after import', () async {
      final Harness alice = await Harness().start(name: 'Алиса', withFamily: true);
      final Harness bob = await Harness().start(name: 'Боб', withFamily: true);
      addTearDown(alice.close);
      addTearDown(bob.close);
      await alice.repo.createGroup(name: 'Общая');
      await bob.repo.createGroup(name: 'Общая');
      final Product p = await alice.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');

      final Verdict first = await alice.repo.putVerdict(
        productRef: p.ref,
        space: Space.group,
        value: VerdictValue.buy,
      );
      await bob.repo.importBundle(await alice.repo.buildGroupExportBundle());
      expect(
        (await bob.repo.watchVerdicts().first).single.value,
        VerdictValue.buy,
      );

      final String aliceId = (await alice.repo.myProfile())!.id;

      // Alice deletes → next version reaches Bob.
      await alice.repo.deleteVerdict(productRef: p.ref, space: Space.group);
      await bob.repo.importBundle(await alice.repo.buildGroupExportBundle());
      Verdict atBob = (await bob.repo.watchVerdicts().first)
          .singleWhere((Verdict v) => v.authorId == aliceId);
      expect(atBob.deleted, isTrue);
      expect(atBob.version, first.version + 1);

      // Alice adds again → next version (not 1) resurrects at Bob too.
      await alice.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.neutral);
      await bob.repo.importBundle(await alice.repo.buildGroupExportBundle());
      atBob = (await bob.repo.watchVerdicts().first)
          .singleWhere((Verdict v) => v.authorId == aliceId);
      expect(atBob.deleted, isFalse);
      expect(atBob.version, first.version + 2);
      expect(atBob.value, VerdictValue.neutral);
    });

    test('lock propagates as a group tombstone; the personal copy is not imported', () async {
      final Harness alice = await Harness().start(name: 'Алиса', withFamily: true);
      final Harness bob = await Harness().start(name: 'Боб', withFamily: true);
      addTearDown(alice.close);
      addTearDown(bob.close);
      await alice.repo.createGroup(name: 'Общая');
      await bob.repo.createGroup(name: 'Общая');
      final Product p = await alice.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');

      await alice.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy);
      await bob.repo.importBundle(await alice.repo.buildGroupExportBundle());
      expect((await bob.repo.watchVerdicts().first), hasLength(1));

      await alice.repo.lockVerdictToPersonal(productRef: p.ref);
      final ExportBundle afterLock = await alice.repo.buildGroupExportBundle();
      expect(afterLock.verdicts.single.deleted, isTrue);
      await bob.repo.importBundle(afterLock);

      // At Bob the verdict is now a tombstone: the product stays in the base
      // with no active verdict, myValue null and no family opinions.
      final List<Verdict> atBob = await bob.repo.watchVerdicts().first;
      expect(atBob.single.deleted, isTrue);
      final List<CatalogRow> rows = buildCatalog(
        products: await bob.repo.watchProducts().first,
        verdicts: atBob,
        myId: (await bob.repo.myProfile())!.id,
        space: Space.group,
        manifest: await bob.repo.readManifest(),
      );
      expect(rows, hasLength(1));
      expect(rows.single.myValue, isNull);
      expect(rows.single.familyCounts, isEmpty);

      // Alice's personal copy exists locally but is not part of any group file.
      final List<Verdict> atAlice = await alice.repo.watchVerdicts().first;
      expect(atAlice.where((Verdict v) => v.space == Space.personal), hasLength(1));
      expect(atAlice.where((Verdict v) => v.space == Space.group).single.deleted, isTrue);
      expect(encodeExportBundle(await alice.repo.buildGroupExportBundle()), isNot(contains(gtinB)));
    });

    test('import is commutative: order of two bundles does not change the outcome', () async {
      final Harness x = await Harness().start(name: 'X', withFamily: true);
      final Harness y = await Harness().start(name: 'Y', withFamily: true);
      addTearDown(x.close);
      addTearDown(y.close);
      final GroupManifest m1 = GroupManifest(
        groupId: 'g1',
        name: 'Группа 1',
        key: 'k1',
        members: <GroupMember>[
          GroupMember(id: 'a', name: 'A', role: MemberRole.owner, joinedAt: t0),
          GroupMember(id: 'b', name: 'B', role: MemberRole.editor, joinedAt: t0),
        ],
      );
      final GroupManifest m2 = GroupManifest(
        groupId: 'g2',
        name: 'Группа 2',
        key: 'k2',
        members: <GroupMember>[
          GroupMember(id: 'c', name: 'C', role: MemberRole.owner, joinedAt: t0),
          GroupMember(id: 'b', name: 'B', role: MemberRole.viewer, joinedAt: t0),
        ],
      );
      final ExportBundle bundleA = bundle(
        manifest: m1,
        authors: <AuthorProfile>[author('a', name: 'A'), author('b', name: 'B')],
        products: <Product>[
          gtinProduct(gtinA, name: 'Йогурт'),
          manualProduct('uuid-a', name: 'Ручной A'),
        ],
        aliases: <CodeAlias>[
          CodeAlias(code: '2010003007911', productRef: gtinA, kind: CodeKind.weight, createdAt: t0),
        ],
        verdicts: <Verdict>[
          verdict(author: 'a', productRef: gtinA, value: VerdictValue.buy, version: 2, stars: 5),
          verdict(author: 'b', productRef: gtinA, value: VerdictValue.never, version: 1),
          verdict(author: 'a', productRef: 'uuid-a', value: VerdictValue.neutral, version: 1),
        ],
      );
      final ExportBundle bundleB = bundle(
        manifest: m2,
        authors: <AuthorProfile>[author('c', name: 'C'), author('b', name: 'B')],
        products: <Product>[
          gtinProduct(gtinA, name: 'Йогурт'),
          gtinProduct(gtinB, name: 'Кефир'),
        ],
        aliases: <CodeAlias>[
          CodeAlias(code: '2010003007911', productRef: gtinB, kind: CodeKind.weight, createdAt: t0),
          CodeAlias(code: '2010001896913', productRef: gtinB, kind: CodeKind.weight, createdAt: t0),
        ],
        verdicts: <Verdict>[
          verdict(author: 'c', productRef: gtinA, value: VerdictValue.buy, version: 1),
          verdict(author: 'b', productRef: gtinA, value: VerdictValue.neutral, version: 2),
          verdict(author: 'c', productRef: gtinB, value: VerdictValue.never, version: 1),
        ],
      );

      await x.repo.importBundle(bundleA);
      await x.repo.importBundle(bundleB);
      await y.repo.importBundle(bundleB);
      await y.repo.importBundle(bundleA);

      expect(await dumpVerdicts(x.repo), await dumpVerdicts(y.repo));
      expect(await dumpProductsAndAliases(x.repo), await dumpProductsAndAliases(y.repo));

      // b's later version (2, neutral) wins over version 1 (never) in both orders.
      final Verdict bVerdict = (await x.repo.watchVerdicts().first)
          .singleWhere((Verdict v) => v.authorId == 'b' && v.productRef == gtinA);
      expect(bVerdict.version, 2);
      expect(bVerdict.value, VerdictValue.neutral);
    });

    test('shopping lists merge commutatively and idempotently at repository level (ADR-040)', () async {
      Future<String> dumpShoppingRows(Harness h) async {
        final List<String> lines = <String>[];
        for (final ShoppingListRow row in await h.db.select(h.db.shoppingLists).get()) {
          final ShoppingList list = ShoppingList(
            id: row.id,
            name: row.name,
            space: row.space,
            groupId: row.groupId,
            createdAt: row.createdAt.toUtc(),
            updatedAt: row.updatedAt.toUtc(),
            version: row.version,
            deleted: row.deleted,
          );
          lines.add('L:${canonicalJson(list.toJson())}');
        }
        for (final ShoppingItemRow row in await h.db.select(h.db.shoppingListItems).get()) {
          final ShoppingItem item = ShoppingItem(
            id: row.id,
            listId: row.listId,
            productRef: row.productRef,
            qtyNeeded: row.qtyNeeded,
            unit: row.unit,
            assigneeId: row.assigneeId,
            note: row.note,
            sortOrder: row.sortOrder,
            takenQty: row.takenQty,
            createdAt: row.createdAt.toUtc(),
            updatedAt: row.updatedAt.toUtc(),
            version: row.version,
            deleted: row.deleted,
          );
          lines.add('I:${canonicalJson(item.toJson())}');
        }
        lines.sort();
        return lines.join('\n');
      }

      final Harness x = await Harness().start(name: 'X', withFamily: true);
      final Harness y = await Harness().start(name: 'Y', withFamily: true);
      addTearDown(x.close);
      addTearDown(y.close);
      final GroupManifest m = manifest(
        groupId: 'g1',
        members: <GroupMember>[
          member('me', name: 'Я', role: MemberRole.owner),
          member('mom', name: 'Мама', role: MemberRole.editor),
        ],
      );
      final ExportBundle bundleA = ExportBundle(
        exportedAt: t0,
        exportKind: ExportKind.group,
        manifest: m,
        authors: <AuthorProfile>[author('me', name: 'Я')],
        products: <Product>[
          gtinProduct(gtinA, name: 'Йогурт'),
          gtinProduct(gtinB, name: 'Кефир'),
        ],
        shoppingLists: <ShoppingList>[
          shoppingList(id: 'l1', name: 'От А', groupId: 'g1', version: 2),
        ],
        shoppingItems: <ShoppingItem>[
          shoppingItem(
            id: 'i-x',
            listId: 'l1',
            productRef: gtinA,
            qtyNeeded: 2,
            version: 2,
          ),
          shoppingItem(
            id: 'i-y',
            listId: 'l1',
            productRef: gtinB,
            qtyNeeded: 1,
            version: 1,
            deleted: true,
          ),
        ],
      );
      final ExportBundle bundleB = ExportBundle(
        exportedAt: t0,
        exportKind: ExportKind.group,
        manifest: m,
        authors: <AuthorProfile>[author('me', name: 'Я')],
        products: <Product>[
          gtinProduct(gtinA, name: 'Йогурт'),
          gtinProduct(gtinB, name: 'Кефир'),
        ],
        shoppingLists: <ShoppingList>[
          shoppingList(id: 'l1', name: 'От Б', groupId: 'g1', version: 3),
        ],
        shoppingItems: <ShoppingItem>[
          shoppingItem(
            id: 'i-x',
            listId: 'l1',
            productRef: gtinA,
            qtyNeeded: 1,
            version: 3,
          ),
          shoppingItem(
            id: 'i-y',
            listId: 'l1',
            productRef: gtinB,
            qtyNeeded: 4,
            version: 2,
          ),
        ],
      );

      await x.repo.importBundle(bundleA);
      await x.repo.importBundle(bundleB);
      await y.repo.importBundle(bundleB);
      await y.repo.importBundle(bundleA);

      expect(await dumpShoppingRows(x), await dumpShoppingRows(y));
      final ShoppingList list =
          (await x.repo.watchShoppingLists(space: Space.group).first).single;
      expect(list.name, 'От Б');
      expect(list.version, 3);
      final List<ShoppingItem> items = await x.repo.shoppingItemsForList('l1');
      expect(items.singleWhere((ShoppingItem i) => i.productRef == gtinA).qtyNeeded, 1);
      expect(items.singleWhere((ShoppingItem i) => i.productRef == gtinB).qtyNeeded, 4);

      // Re-import is idempotent.
      final ImportResult again = await x.repo.importBundle(bundleB);
      expect(again.shoppingListsChanged, 0);
      expect(again.shoppingItemsChanged, 0);
      expect(await dumpShoppingRows(x), await dumpShoppingRows(y));
    });

    test('schema, broken and invalid files are refused atomically (test 16)', () async {
      final Harness h = await Harness().start(withFamily: true);
      addTearDown(h.close);
      await h.repo.createGroup(name: 'Семья');
      final Product existing = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      await h.repo.putVerdict(productRef: existing.ref, space: Space.group, value: VerdictValue.buy);

      final String beforeVerdicts = await dumpVerdicts(h.repo);
      final String beforeProducts = await dumpProductsAndAliases(h.repo);

      final Map<String, dynamic> newer = <String, dynamic>{
        'format': kExportFormat,
        'schema_version': 2,
        'export_kind': 'group',
      };
      await expectLater(
        h.repo.importFromSource(jsonEncode(newer)),
        throwsA(isA<ImportFormatException>().having((ImportFormatException e) => e.problem, 'problem', ImportProblem.newerSchema)),
      );
      await expectLater(
        h.repo.importFromSource('{broken'),
        throwsA(isA<ImportFormatException>().having((ImportFormatException e) => e.problem, 'problem', ImportProblem.brokenJson)),
      );

      // A structurally valid bundle with one bad verdict is refused as a whole:
      // the valid product from the same bundle must NOT appear in the database.
      final ExportBundle good = bundle(
        manifest: (await h.repo.readManifest())!,
        authors: <AuthorProfile>[author('me', name: 'Я')],
        products: <Product>[gtinProduct(gtinB, name: 'Новый товар')],
        verdicts: <Verdict>[verdict(author: 'me', productRef: gtinB)],
      );
      final ExportBundle tampered = good.copyWith(
        verdicts: <Verdict>[
          verdict(author: 'me', productRef: gtinB),
          verdict(author: 'me', productRef: '00000000000000'), // missing product
        ],
      );
      await expectLater(h.repo.importBundle(tampered), throwsA(isA<ImportFormatException>()));

      expect(await dumpVerdicts(h.repo), beforeVerdicts);
      expect(await dumpProductsAndAliases(h.repo), beforeProducts);
      expect(await h.repo.productByRef(gtinB), isNull);

      // Even when validation already passed, a failure inside the transaction
      // rolls everything back (atomicity).
      final ExportBundle unknownAuthor = good.copyWith(
        verdicts: <Verdict>[verdict(author: 'ghost', productRef: gtinB)],
      );
      await expectLater(h.repo.importBundle(unknownAuthor), throwsA(isA<ImportFormatException>()));
      expect(await h.repo.productByRef(gtinB), isNull);
    });

    test('foreign group: authors merge into my group, authorship is preserved, preview is honest', () async {
      final Harness h = await Harness().start(name: 'Я', withFamily: true);
      addTearDown(h.close);
      final GroupManifest mine = await h.repo.createGroup(name: 'Моя семья');
      final Product mineProduct = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      await h.repo.putVerdict(productRef: mineProduct.ref, space: Space.group, value: VerdictValue.buy);

      final GroupManifest foreign = manifest(
        groupId: 'foreign-group',
        name: 'Чужая семья',
        key: 'foreign-key',
        members: <GroupMember>[
          member('stranger', name: 'Чужой', emoji: '🧔', role: MemberRole.owner),
          member('wife', name: 'Жена', emoji: '👩', role: MemberRole.viewer),
        ],
      );
      final ExportBundle foreignBundle = bundle(
        manifest: foreign,
        authors: <AuthorProfile>[
          author('stranger', name: 'Чужой', emoji: '🧔'),
          author('wife', name: 'Жена', emoji: '👩'),
        ],
        products: <Product>[
          gtinProduct(gtinA, name: 'Йогурт'), // same GTIN as mine → no duplicate
          gtinProduct(gtinB, name: 'Кефир'),
          manualProduct('uuid-foreign', name: 'Чужой ручной товар'),
        ],
        verdicts: <Verdict>[
          verdict(author: 'stranger', productRef: gtinA, value: VerdictValue.never, note: 'не понравился'),
          verdict(author: 'wife', productRef: gtinB, value: VerdictValue.buy, stars: 5),
          verdict(author: 'stranger', productRef: 'uuid-foreign', value: VerdictValue.neutral),
        ],
      );
      final String source = encodeExportBundle(foreignBundle);

      final ImportPreview preview = await h.repo.previewImportSource(source);
      expect(preview.isGroup, isTrue);
      expect(preview.mergesForeignGroup, isTrue);
      expect(preview.createsGroup, isFalse);
      expect(preview.newProducts, 2);
      expect(preview.updatedProducts, 0);
      expect(preview.newVerdicts, 3);
      expect(preview.newAuthors, 2);
      expect(preview.bundle.manifest!.name, 'Чужая семья');
      // Preview did not write anything.
      expect((await h.repo.watchVerdicts().first), hasLength(1));
      expect(await h.repo.productByRef(gtinB), isNull);

      final ImportResult result = await h.repo.importFromSource(source);
      expect(result.verdictsAdded, 3);
      expect(result.productsAdded, 2);
      expect(result.authorsAdded, 2);
      expect(result.groupMerged, isTrue);
      expect(result.groupCreated, isFalse);

      // My group keeps its identity; foreign authors are members with preserved
      // authorship; the foreign owner is not an owner in my group.
      final GroupManifest merged = (await h.repo.readManifest())!;
      expect(merged.groupId, mine.groupId);
      expect(merged.name, 'Моя семья');
      expect(merged.key, mine.key);
      expect(merged.members.map((GroupMember m) => m.id).toSet(), <String>{
        (await h.repo.myProfile())!.id,
        'stranger',
        'wife',
      });
      expect(merged.memberById('stranger')!.role, MemberRole.editor);
      expect(merged.memberById('wife')!.role, MemberRole.viewer);

      final List<Verdict> verdicts = await h.repo.watchVerdicts().first;
      expect(verdicts, hasLength(4));
      expect(
        verdicts.singleWhere((Verdict v) => v.authorId == 'wife').productRef,
        gtinB,
      );
      expect(
        verdicts.singleWhere((Verdict v) => v.authorId == 'stranger' && v.productRef == gtinA).note,
        'не понравился',
      );
      // No duplicate product for the same GTIN.
      final List<Product> products = await h.repo.watchProducts().first;
      expect(products.where((Product p) => p.gtin == gtinA), hasLength(1));
      expect(products, hasLength(3));

      // The catalog shows all three authors' opinions on the shared product.
      final List<CatalogRow> rows = buildCatalog(
        products: products,
        verdicts: verdicts,
        myId: (await h.repo.myProfile())!.id,
        space: Space.group,
        manifest: merged,
        query: 'йогурт',
      );
      expect(rows, hasLength(1));
      expect(rows.single.myValue, VerdictValue.buy);
      expect(rows.single.familyCount(VerdictValue.never), 1);
      expect(rows.single.familyCount(VerdictValue.buy), 0);
    });

    test('importing a group when I have no group adopts it and adds me as owner', () async {
      final Harness h = await Harness().start(name: 'Я');
      addTearDown(h.close);
      final GroupManifest foreign = manifest(
        groupId: 'foreign',
        name: 'Чужая семья',
        members: <GroupMember>[member('other', name: 'Другой', role: MemberRole.owner)],
      );
      final ExportBundle b = bundle(
        manifest: foreign,
        authors: <AuthorProfile>[author('other', name: 'Другой')],
        products: <Product>[gtinProduct(gtinA, name: 'Йогурт')],
        verdicts: <Verdict>[verdict(author: 'other', productRef: gtinA)],
      );

      final ImportPreview preview = await h.repo.previewImportBundle(b);
      expect(preview.createsGroup, isTrue);
      expect(preview.mergesForeignGroup, isFalse);

      final ImportResult result = await h.repo.importBundle(b);
      expect(result.groupCreated, isTrue);
      final GroupManifest adopted = (await h.repo.readManifest())!;
      expect(adopted.groupId, 'foreign');
      expect(adopted.members, hasLength(2));
      expect(
        adopted.members.singleWhere((GroupMember m) => m.name == 'Я').role,
        MemberRole.owner,
      );
      expect(adopted.members.singleWhere((GroupMember m) => m.id == 'other').role, MemberRole.owner);
    });

    test('personal backup imports into the personal space without creating a group', () async {
      final Harness source = await Harness().start(name: 'Старый телефон');
      addTearDown(source.close);
      final Product p = await source.repo.createManualProduct(name: 'Бабушкин суп');
      await source.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        note: 'очень вкусно',
      );
      final ExportBundle backup = await source.repo.buildPersonalBackupBundle();

      final Harness target = await Harness().start(name: 'Новый телефон');
      addTearDown(target.close);
      final ImportPreview preview = await target.repo.previewImportBundle(backup);
      expect(preview.isGroup, isFalse);
      expect(preview.createsGroup, isFalse);
      expect(preview.newVerdicts, 1);
      expect(preview.newProducts, 1);

      await target.repo.importBundle(backup);
      expect(await target.repo.readManifest(), isNull);
      final List<Verdict> verdicts = await target.repo.watchVerdicts().first;
      expect(verdicts.single.space, Space.personal);
      expect(verdicts.single.note, 'очень вкусно');
      expect(verdicts.single.authorId, (await source.repo.myProfile())!.id);

      final List<CatalogRow> personal = buildCatalog(
        products: await target.repo.watchProducts().first,
        verdicts: verdicts,
        myId: (await target.repo.myProfile())!.id,
        space: Space.personal,
        manifest: null,
      );
      expect(personal, hasLength(1));
      expect(personal.single.product.name, 'Бабушкин суп');
    });
  });

  group('freshness (> 24 h) and catalog', () {
    test('family author becomes stale only after more than 24 hours', () async {
      final Harness h = await Harness().start(name: 'Я', withFamily: true);
      addTearDown(h.close);
      final GroupManifest mine = await h.repo.createGroup(name: 'Семья');
      final ExportBundle b = bundle(
        manifest: mine.copyWith(
          members: <GroupMember>[
            ...mine.members,
            member('mom', name: 'Мама', emoji: '👩', role: MemberRole.editor),
          ],
        ),
        authors: <AuthorProfile>[
          AuthorProfile(id: (await h.repo.myProfile())!.id, name: 'Я'),
          author('mom', name: 'Мама', emoji: '👩'),
        ],
        products: <Product>[gtinProduct(gtinA, name: 'Йогурт')],
        verdicts: <Verdict>[verdict(author: 'mom', productRef: gtinA, value: VerdictValue.buy, version: 1)],
      );
      await h.repo.importBundle(b);

      final List<AuthorProfile> authors = await h.repo.watchAuthors().first;
      final Map<String, Map<String, DateTime>> freshness =
          await h.repo.watchGroupFreshness().first;
      final DateTime? momAt = freshness[mine.groupId]?['mom'];
      expect(momAt, h.now);
      final AuthorProfile momProfile =
          authors.singleWhere((AuthorProfile a) => a.id == 'mom').copyWith(lastReceivedAt: momAt);
      expect(isStaleAuthor(momProfile, h.now), isFalse);

      h.advance(const Duration(hours: 24));
      expect(isStaleAuthor(momProfile, h.now), isFalse, reason: 'exactly 24 h is not "> 24 h"');

      h.advance(const Duration(minutes: 1));
      expect(isStaleAuthor(momProfile, h.now), isTrue);
      // My own profile has no freshness timestamp → never stale.
      expect(isStaleAuthor(authors.singleWhere((AuthorProfile a) => a.name == 'Я'), h.now), isFalse);
    });

    test('catalog search over 1000 products stays under 200 ms (S1)', () async {
      final Harness h = await Harness().start(name: 'Я');
      addTearDown(h.close);
      final String me = (await h.repo.myProfile())!.id;
      final DateTime created = h.now;

      final List<ProductsCompanion> productRows = <ProductsCompanion>[];
      final List<VerdictsCompanion> verdictRows = <VerdictsCompanion>[];
      for (var i = 0; i < 1000; i++) {
        final String gtin = (4600000000000 + i).toString().padLeft(13, '0');
        final String name = i == 777 ? 'Йогурт клубничный 777' : 'Товар номер $i ${i.isEven ? 'кефир' : 'сыр'}';
        productRows.add(
          ProductsCompanion.insert(
            ref: gtin,
            localId: 'local-$i',
            gtin: Value<String?>(gtin),
            name: name,
            source: ProductSource.off,
            createdAt: created,
          ),
        );
        verdictRows.add(
          VerdictsCompanion.insert(
            authorId: me,
            productRef: gtin,
            space: Space.personal,
            value: i.isEven ? VerdictValue.buy : VerdictValue.never,
            updatedAt: created,
            version: 1,
          ),
        );
      }
      await h.db.batch((Batch batch) {
        batch.insertAll(h.db.products, productRows);
        batch.insertAll(h.db.verdicts, verdictRows);
      });

      final Stopwatch sw = Stopwatch()..start();
      final List<Product> products = await h.repo.watchProducts().first;
      final List<Verdict> verdicts = await h.repo.watchVerdicts().first;
      final List<CatalogRow> found = buildCatalog(
        products: products,
        verdicts: verdicts,
        myId: me,
        space: Space.personal,
        manifest: null,
        query: 'клубничный 777',
      );
      sw.stop();

      expect(found, hasLength(1));
      expect(found.single.product.name, contains('777'));
      expect(sw.elapsedMilliseconds, lessThan(200));

      final List<CatalogRow> red = buildCatalog(
        products: products,
        verdicts: verdicts,
        myId: me,
        space: Space.personal,
        manifest: null,
        filter: CatalogFilter.never,
      );
      expect(red, hasLength(500));
      expect(red.every((CatalogRow r) => r.myValue == VerdictValue.never), isTrue);
    });
  });

  group('product deletion and verdict tombstones', () {
    test('deleteVerdict keeps the product and its catalog row', () async {
      final Harness h = await Harness().start(withFamily: true);
      addTearDown(h.close);
      await h.repo.createGroup(name: 'Семья');
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        note: 'вкусный',
      );
      await h.repo.deleteVerdict(productRef: p.ref, space: Space.personal);
      final List<Verdict> verdicts = await h.repo.watchVerdicts().first;
      expect(verdicts.single.deleted, isTrue);
      expect(await h.repo.productByRef(p.ref), isNotNull);
      final List<CatalogRow> rows = buildCatalog(
        products: await h.repo.watchProducts().first,
        verdicts: verdicts,
        myId: (await h.repo.myProfile())!.id,
        space: Space.personal,
        manifest: null,
      );
      expect(rows, hasLength(1));
      expect(rows.single.product.ref, p.ref);
      expect(rows.single.myValue, isNull);
      expect(rows.single.myNote, isNull);
    });

    test('deleteProduct removes product, verdicts, codes, try item and shopping lines', () async {
      final Harness h = await Harness().start(withFamily: true);
      addTearDown(h.close);
      await h.repo.createGroup(name: 'Семья');
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      final Product other = await h.repo.createManualProduct(name: 'Другой товар');
      await h.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.buy);
      await h.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.never);
      await h.repo.bindCode(code: '2010003007911', productRef: p.ref, kind: CodeKind.weight);
      await h.repo.addTryItem(p.ref);
      final ShoppingList list = await h.repo.createShoppingList(name: 'На неделю');
      await h.repo.addShoppingItem(listId: list.id, productRef: p.ref, qtyNeeded: 1, unit: 'шт');
      await h.repo.addShoppingItem(listId: list.id, productRef: other.ref, qtyNeeded: 1, unit: 'шт');

      await h.repo.deleteProduct(p.ref);

      expect(await h.repo.productByRef(p.ref), isNull);
      expect(await h.repo.productByRef(other.ref), isNotNull);
      expect(await h.repo.watchVerdicts().first, isEmpty);
      expect(await h.repo.watchAliases().first, isEmpty);
      expect(await h.repo.watchTryItems().first, isEmpty);
      final List<ShoppingItem> items = await h.repo.shoppingItemsForList(list.id);
      expect(items, hasLength(1));
      expect(items.single.productRef, other.ref);
      await expectLater(() => h.repo.deleteProduct(p.ref), throwsArgumentError);
    });

    test('deleteProductInContext keeps the product and its other spaces intact', () async {
      final Harness h = await Harness().start(withFamily: true);
      addTearDown(h.close);
      final GroupManifest group = await h.repo.createGroup(name: 'Семья');
      final Product p = await h.repo.quickAddProduct(gtin14: gtinA, name: 'Йогурт');
      final String myId = (await h.repo.myProfile())!.id;
      await h.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.buy);
      await h.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.never);
      await h.repo.bindCode(code: '2010003007911', productRef: p.ref, kind: CodeKind.weight);
      await h.repo.addTryItem(p.ref);
      final ShoppingList personalList = await h.repo.createShoppingList(name: 'Личный список');
      final ShoppingList groupList = await h.repo.createShoppingList(
        name: 'Групповой список',
        space: Space.group,
      );
      await h.repo.addShoppingItem(
        listId: personalList.id,
        productRef: p.ref,
        qtyNeeded: 1,
        unit: 'шт',
      );
      await h.repo.addShoppingItem(
        listId: groupList.id,
        productRef: p.ref,
        qtyNeeded: 1,
        unit: 'шт',
      );

      // Delete in Personal: group verdict, group list line and product stay.
      await h.repo.deleteProductInContext(p.ref, space: Space.personal);
      expect(await h.repo.productByRef(p.ref), isNotNull);
      expect(await h.repo.aliasByCode('2010003007911'), isNotNull);
      final List<Verdict> afterPersonal = await h.repo.watchVerdicts().first;
      expect(
        afterPersonal.any(
          (Verdict v) =>
              v.authorId == myId &&
              v.productRef == p.ref &&
              v.space == Space.personal,
        ),
        isFalse,
      );
      expect(
        afterPersonal.any(
          (Verdict v) =>
              v.authorId == myId &&
              v.productRef == p.ref &&
              v.space == Space.group &&
              v.version >= 1,
        ),
        isTrue,
      );
      expect(await h.repo.shoppingItemsForList(personalList.id), isEmpty);
      expect(await h.repo.shoppingItemsForList(groupList.id), hasLength(1));
      expect(await h.repo.watchTryItems().first, isEmpty);

      // Delete in the group: no references remain, so the row is removed too.
      await h.repo.deleteProductInContext(
        p.ref,
        space: Space.group,
        groupId: group.groupId,
      );
      expect(await h.repo.productByRef(p.ref), isNull);
      expect(await h.repo.watchVerdicts().first, isEmpty);
      expect(await h.repo.watchAliases().first, isEmpty);
      expect(await h.repo.shoppingItemsForList(groupList.id), isEmpty);
    });

    test('deleteProductInContext in a group keeps personal verdict and origin', () async {
      final Harness h = await Harness().start(withFamily: true);
      addTearDown(h.close);
      final GroupManifest group = await h.repo.createGroup(name: 'Семья');
      await h.repo.setActiveSpace(Space.personal);
      final Product p = await h.repo.createManualProduct(name: 'Домашний');
      await h.repo.putVerdict(productRef: p.ref, space: Space.personal, value: VerdictValue.buy);
      await h.repo.setActiveSpace(Space.group);
      await h.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy);

      await h.repo.deleteProductInContext(
        p.ref,
        space: Space.group,
        groupId: group.groupId,
      );
      expect(await h.repo.productByRef(p.ref), isNotNull);
      final List<Verdict> verdicts = await h.repo.watchVerdicts().first;
      expect(verdicts.where((Verdict v) => v.space == Space.group), isEmpty);
      expect(verdicts.where((Verdict v) => v.space == Space.personal), hasLength(1));
    });
  });
}

