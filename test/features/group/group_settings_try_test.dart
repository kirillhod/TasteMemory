import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/files/share_gateway.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/core/sync_core/photo_archive.dart';
import 'package:tastememory/features/group/create_group_screen.dart';
import 'package:tastememory/features/group/group_page.dart';
import 'package:tastememory/features/group/import_preview_screen.dart';
import 'package:tastememory/features/group/invite_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';
import 'package:tastememory/features/try_queue/try_queue_page.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../support/test_harness.dart';

const String gtinYogurt = '04605825007430';
const String gtinKefir = '04607003121549';
const String _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

ExportBundle foreignGroupBundle() => ExportBundle(
  exportedAt: DateTime.utc(2026, 12, 20),
  exportKind: ExportKind.group,
  manifest: GroupManifest(
    groupId: 'foreign',
    name: 'Чужая группа',
    key: 'foreign-key',
    members: <GroupMember>[
      GroupMember(
        id: 'other',
        name: 'Другой',
        emoji: '🧔',
        role: MemberRole.owner,
        joinedAt: DateTime.utc(2026, 1, 1),
      ),
    ],
  ),
  authors: const <AuthorProfile>[AuthorProfile(id: 'other', name: 'Другой', emoji: '🧔')],
  products: <Product>[
    Product(
      localId: 'local-1',
      gtin: gtinYogurt,
      name: 'Йогурт',
      source: ProductSource.off,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  ],
  verdicts: <Verdict>[
    Verdict(
      authorId: 'other',
      productRef: gtinYogurt,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'огонь',
      updatedAt: DateTime.utc(2026, 12, 20),
      version: 1,
    ),
  ],
);

void main() {
  setUpAll(setUpTestHarness);

  group('family (S6, Phase 1 part)', () {
    testWidgets('create family: form → D1 consent → manifest → invite QR → invite file', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);

      await tester.pumpWidget(wrapApp(h, const CreateGroupScreen()));
      await tester.pumpAndSettle();

      expect(find.text('New group'), findsOneWidget);
      final List<TextField> fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields[0].controller!.text, 'Group');
      expect(fields[1].controller!.text, '👥');
      expect(fields[2].controller!.text, 'Me');
      expect(fields[3].controller!.text, '🙂');

      await tester.enterText(find.byType(TextField).at(0), 'Наша семья');
      await tester.enterText(find.byType(TextField).at(1), '🏠');
      await tester.enterText(find.byType(TextField).at(2), 'Кирилл');
      await tester.pump();
      await tester.tap(find.text('Create and show invite'));
      await tester.pumpAndSettle();

      // D1 "What others will see" is shown to the creator with explicit consent.
      expect(find.text('What others will see'), findsOneWidget);
      expect(find.textContaining('They will NOT see your personal verdicts'), findsOneWidget);
      FilledButton confirm() =>
          tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'));
      expect(confirm().onPressed, isNull);
      await tester.tap(find.text('I understand that this data will be available to the group members'));
      await tester.pumpAndSettle();
      expect(confirm().onPressed, isNotNull);
      // Nothing is stored before the consent is confirmed.
      expect(await h.repo.readManifest(), isNull);

      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      final GroupManifest manifest = (await h.repo.readManifest())!;
      expect(manifest.name, 'Наша семья');
      expect(manifest.emoji, '🏠');
      expect(manifest.members.single.name, 'Кирилл');
      expect(manifest.members.single.role, MemberRole.owner);
      expect(manifest.key, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect((await h.repo.myProfile())!.name, 'Кирилл');

      // S6.2: big QR invite.
      expect(find.text('Group invite'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);

      final String inviteLink = Invite.fromManifest(manifest).toWebUri().toString();
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(h.share.calls, 1);
      expect(h.share.lastSubject, 'Group invite');
      expect(h.share.lastText, contains('“Наша семья”'));
      expect(h.share.lastText, endsWith('\n\n$inviteLink'));

      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async => null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.tap(find.text('Copy link'));
      await tester.pumpAndSettle();
      expect(find.text('Link copied'), findsOneWidget);

      await tester.tap(find.text('Save invite file'));
      await tester.pumpAndSettle();
      expect(h.files.lastExportedName, startsWith('tastememory-invite-'));
      final Map<String, dynamic> inviteJson =
          jsonDecode(h.files.lastExportedContent!) as Map<String, dynamic>;
      expect(inviteJson['format'], 'tastememory.invite');
      expect(inviteJson['group_id'], manifest.groupId);
      expect(inviteJson['key'], manifest.key);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('create group from another group base copies only my verdicts (ADR-057)', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      final GroupManifest family = await h.repo.createGroup(name: 'Семья');
      final Product yogurt = await h.repo.createManualProduct(name: 'Йогурт');
      await h.repo.putVerdict(
        productRef: yogurt.ref,
        space: Space.group,
        value: VerdictValue.buy,
        note: 'моё',
      );
      await seedFamilyOpinion(
        h,
        productRef: yogurt.ref,
        productName: 'Йогурт',
        value: VerdictValue.never,
        note: 'мамино',
      );

      await tester.pumpWidget(wrapApp(h, const CreateGroupScreen()));
      await tester.pumpAndSettle();
      expect(find.text('New group base'), findsOneWidget);
      expect(find.text('Empty'), findsOneWidget);
      expect(find.text('Copy from “Семья”'), findsOneWidget);
      final List<ChoiceChip> chips =
          tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)).toList();
      expect(chips.first.selected, isTrue);
      expect(chips[1].selected, isFalse);

      await tester.enterText(find.byType(TextField).at(0), 'Друзья');
      await tester.tap(find.text('Copy from “Семья”'));
      await tester.pump();
      await tester.tap(find.text('Create and show invite'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I understand that this data will be available to the group members'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      final GroupManifest created = (await h.repo.readManifest())!;
      expect(created.name, 'Друзья');
      expect(created.groupId, isNot(family.groupId));
      final List<Verdict>? copied = await tester.runAsync(
        () => h.repo.watchVerdictsFor(space: Space.group, groupId: created.groupId).first,
      );
      expect(copied!.map((Verdict v) => v.note), <String>['моё']);
      await unmountApp(tester);
    });

    testWidgets('invite share failure shows an honest snackbar', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      final GroupManifest manifest = await h.repo.createGroup(name: 'Наша семья');
      h.share.nextError = const ShareUnavailableException();

      await tester.pumpWidget(wrapApp(h, InviteScreen(manifest: manifest)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(find.text('Could not open the share sheet'), findsOneWidget);
      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('family panel: members, roles, freshness, group export excludes personal data', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Me');
      await h.repo.createGroup(name: 'Моя семья');
      final Product shared = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await h.repo.putVerdict(
        productRef: shared.ref,
        space: Space.group,
        value: VerdictValue.buy,
        note: 'семейное',
      );
      await h.repo.setActiveSpace(Space.personal);
      final Product secret = await h.repo.createManualProduct(name: 'Секретный торт');
      await h.repo.putVerdict(
        productRef: secret.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        note: 'ЛИЧНОЕ-СЕКРЕТ',
      );
      await h.repo.setActiveSpace(Space.group);
      await seedFamilyOpinion(
        h,
        productRef: shared.ref,
        productName: 'Йогурт',
        value: VerdictValue.never,
        receivedAgo: const Duration(hours: 2),
      );

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);

      expect(find.text('Моя семья'), findsWidgets);
      expect(find.text('Members'), findsOneWidget);
      expect(find.text('you'), findsOneWidget);
      expect(find.text('owner'), findsOneWidget);
      expect(find.text('Мама'), findsOneWidget);
      expect(find.text('2 h ago'), findsOneWidget);

      // Save to files → data only (secondary action): only group-space data,
      // never personal notes/products.
      await tester.tap(find.byTooltip('Share and export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save to files'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Data only (JSON)'));
      await tester.pumpAndSettle();
      expect(h.files.lastExportedName, startsWith('tastememory-group-Моя-семья-'));
      final String groupJson = h.files.lastExportedContent!;
      expect(groupJson, contains('"name": "Моя семья"'));
      expect(groupJson, contains('семейное'));
      expect(groupJson, isNot(contains('ЛИЧНОЕ-СЕКРЕТ')));
      expect(groupJson, isNot(contains('Секретный торт')));
      final ExportBundle bundle = decodeExportBundle(groupJson);
      expect(bundle.exportKind, ExportKind.group);
      expect(bundle.manifest!.name, 'Моя семья');
      expect(bundle.verdicts.every((Verdict v) => v.space == Space.group), isTrue);
      expect(bundle.products.map((Product p) => p.ref), <String>[shared.ref]);

      // "Sync" opens the real LAN sync screen (fake LAN node in tests).
      await tester.tap(find.text('Sync'));
      await tester.pumpAndSettle();
      expect(find.text('Sync'), findsOneWidget);
      expect(find.textContaining('Nobody is visible on the local network yet'), findsOneWidget);
      expect(h.lan.startCalls, greaterThanOrEqualTo(1));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('group page: larger QR, primary actions visible, secondary actions in menus', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Me');
      await h.repo.createGroup(name: 'Семья');

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);

      final QrImageView qr = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qr.size, greaterThanOrEqualTo(140));
      expect(find.text('Group invite'), findsOneWidget);
      expect(find.text('Sync'), findsOneWidget);
      expect(find.text('Share'), findsNothing);
      expect(find.text('Save invite file'), findsNothing);
      expect(find.text('Share group'), findsNothing);
      expect(find.text('Save to files'), findsNothing);
      expect(find.text('Import file'), findsNothing);

      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Save invite file'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Share and export'));
      await tester.pumpAndSettle();
      expect(find.text('Share group'), findsOneWidget);
      expect(find.text('Save to files'), findsOneWidget);
      expect(find.text('Import file'), findsOneWidget);
      // Sharing the group is the primary action: it comes before saving/import.
      expect(
        tester.getTopLeft(find.text('Share group')).dy,
        lessThan(tester.getTopLeft(find.text('Save to files')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Save to files')).dy,
        lessThan(tester.getTopLeft(find.text('Import file')).dy),
      );
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await unmountApp(tester);
    });

    testWidgets('group page: share is always the photo ZIP and excludes personal data', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      final Directory dir = Directory.systemTemp.createTempSync('tm_group_share_');
      addTearDown(() {
        try {
          dir.deleteSync(recursive: true);
        } on Object {
          // best-effort cleanup
        }
      });
      final Uint8List photoBytes = Uint8List.fromList(base64Decode(_pngBase64));
      final File photo = File('${dir.path}/p.png')..writeAsBytesSync(photoBytes);
      await h.onboard(withFamily: true, name: 'Me');
      await h.repo.createGroup(name: 'Семья');
      final Product shared = await h.repo.createManualProduct(
        name: 'Сыр',
        photoPath: photo.path,
      );
      await h.repo.putVerdict(
        productRef: shared.ref,
        space: Space.group,
        value: VerdictValue.buy,
        note: 'вкусный',
      );
      await h.repo.setActiveSpace(Space.personal);
      final Product secret = await h.repo.createManualProduct(name: 'Секрет');
      await h.repo.putVerdict(
        productRef: secret.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        note: 'ЛИЧНОЕ-СЕКРЕТ',
      );
      await h.repo.setActiveSpace(Space.group);

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);
      await tester.tap(find.byTooltip('Share and export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share group'));
      await tester.pumpAndSettle();

      expect(find.textContaining('It is not encrypted'), findsOneWidget);
      expect(find.textContaining('Personal data is never included'), findsOneWidget);
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      expect(h.share.fileCalls, 1);
      expect(h.files.lastExportedName, isNull);
      expect(
        h.share.lastFileName,
        matches(RegExp(r'^tastememory-group-Семья-\d{8}-\d{4}-with-photos\.zip$')),
      );
      expect(h.share.lastFileMime, 'application/zip');
      final DecodedExportArchive archive = decodeExportBytes(h.share.lastFileBytes!);
      expect(archive.bundle.exportKind, ExportKind.group);
      expect(archive.bundle.manifest!.name, 'Семья');
      expect(archive.bundle.verdicts.every((Verdict v) => v.space == Space.group), isTrue);
      expect(archive.bundle.verdicts.single.note, 'вкусный');
      expect(archive.bundle.products.map((Product p) => p.ref), <String>[shared.ref]);
      expect(archive.photos[photoHashHex(photoBytes)], photoBytes);
      await unmountApp(tester);
    });

    testWidgets('group page: save offers the photo ZIP or data-only JSON', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Me');
      await h.repo.createGroup(name: 'Семья');
      final Product product = await h.repo.createManualProduct(name: 'Сыр');
      await h.repo.putVerdict(
        productRef: product.ref,
        space: Space.group,
        value: VerdictValue.buy,
      );

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);

      await tester.tap(find.byTooltip('Share and export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save to files'));
      await tester.pumpAndSettle();
      expect(find.text('With photos (ZIP)'), findsOneWidget);
      expect(find.text('Data only (JSON)'), findsOneWidget);
      await tester.tap(find.text('Data only (JSON)'));
      await tester.pumpAndSettle();
      expect(h.files.lastExportedName, endsWith('.json'));
      final ExportBundle jsonBundle = decodeExportBundle(h.files.lastExportedContent!);
      expect(jsonBundle.exportKind, ExportKind.group);
      await drainSnackBars(tester);

      await tester.tap(find.byTooltip('Share and export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save to files'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('With photos (ZIP)'));
      await tester.pumpAndSettle();
      expect(h.files.lastExportedName, endsWith('-with-photos.zip'));
      expect(h.files.lastExportedMime, 'application/zip');
      final DecodedExportArchive zipArchive = decodeExportBytes(h.files.lastExportedBytes!);
      expect(zipArchive.bundle.exportKind, ExportKind.group);
      expect(zipArchive.bundle.verdicts.single.productRef, product.ref);
      await unmountApp(tester);
    });

    testWidgets('import "подарок базы": preview → confirm → atomic merge; a foreign group is adopted', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      h.files.nextImportContent = encodeExportBundle(foreignGroupBundle());

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);
      expect(find.text('Group base'), findsOneWidget);

      await tester.tap(find.text('Import file'));
      await tester.pumpAndSettle();

      // Preview screen: nothing has been written yet.
      expect(find.text('Import preview'), findsOneWidget);
      expect(find.text('Group export “Чужая группа”'), findsOneWidget);
      expect(find.textContaining('The group “Чужая группа” will be created'), findsOneWidget);
      expect(find.textContaining('New products: 1 · new verdicts: 1'), findsOneWidget);
      expect(await h.repo.readManifest(), isNull);

      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      expect(find.text('Import complete'), findsOneWidget);
      expect(find.textContaining('Products added: 1, verdicts added: 1'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      // Back on the family page: the group is adopted, me is owner, authorship kept.
      expect(find.byType(ImportPreviewScreen), findsNothing);
      final GroupManifest manifest = (await h.repo.readManifest())!;
      final String me = await h.myId();
      expect(manifest.groupId, 'foreign');
      expect(manifest.memberById(me)!.role, MemberRole.owner);
      expect(manifest.memberById('other')!.role, MemberRole.owner);
      expect(find.text('Members'), findsOneWidget);
      expect(find.text('Другой'), findsOneWidget);
      final List<Verdict> verdicts = await repoVerdicts(tester, h);
      expect(verdicts.single.authorId, 'other');
      expect(verdicts.single.note, 'огонь');

      await unmountApp(tester);
    });

    testWidgets('import refusal: newer schema and broken JSON are rejected honestly; nothing changes', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);

      h.files.nextImportContent = jsonEncode(<String, Object?>{
        'format': 'tastememory.export',
        'schema_version': 99,
        'export_kind': 'group',
        'exported_at': '2026-12-24T12:00:00.000Z',
      });
      await tester.tap(find.text('Import file'));
      await tester.pumpAndSettle();
      expect(find.text('Import is not possible'), findsOneWidget);
      expect(find.textContaining('created by a newer version of TasteMemory'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(await h.repo.readManifest(), isNull);
      expect(await repoProducts(tester, h), isEmpty);

      h.files.nextImportContent = '{broken json';
      await tester.tap(find.text('Import file'));
      await tester.pumpAndSettle();
      expect(find.text('Import is not possible'), findsOneWidget);
      expect(find.textContaining('damaged or is not a TasteMemory export'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(await h.repo.readManifest(), isNull);

      await unmountApp(tester);
    });
  });

  group('settings (S7)', () {
    testWidgets('trust model and personal JSON backup export', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Me');
      await h.repo.createGroup(name: 'Семья');
      final Product shared = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await h.repo.putVerdict(
        productRef: shared.ref,
        space: Space.group,
        value: VerdictValue.buy,
        note: 'групповое',
      );
      final Product secret = await h.repo.createManualProduct(name: 'Секрет');
      await h.repo.putVerdict(
        productRef: secret.ref,
        space: Space.personal,
        value: VerdictValue.never,
        note: 'ЛИЧНОЕ-СЕКРЕТ',
      );

      await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
      await settleDatabase(tester);

      // Trust model lives on the About sub-page.
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.text('Trust model'), findsOneWidget);
      await tester.tap(find.text('Trust model'));
      await tester.pumpAndSettle();
      expect(find.text('Invite key'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Personal backup sub-page: SAF export contains personal data only.
      await tester.tap(find.text('Backup'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('JSON only (no photos)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('JSON only (no photos)'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(h.files.lastExportedName, startsWith('tastememory-personal-backup-'));
      final String backupJson = h.files.lastExportedContent!;
      final ExportBundle backup = decodeExportBundle(backupJson);
      expect(backup.exportKind, ExportKind.personalBackup);
      expect(backup.verdicts.single.note, 'ЛИЧНОЕ-СЕКРЕТ');
      expect(backupJson, isNot(contains('групповое')));

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('language setting: system / Русский / English persists in settings', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);

      await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
      await settleDatabase(tester);
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('System'), findsNWidgets(2));

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.appLanguage), 'en');

      await tester.tap(find.text('Russian'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.appLanguage), 'ru');

      await tester.tap(find.text('System').first);
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.appLanguage), 'system');
      await unmountApp(tester);
    });

  });

  group('try queue (S4)', () {
    testWidgets('reminder banner, visible rate/remove buttons, rating empties the queue', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      await h.repo.createGroup(name: 'Семья');
      final Product yogurt = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      final Product kefir = await h.repo.quickAddProduct(gtin14: gtinKefir, name: 'Кефир');
      await h.repo.addTryItem(yogurt.ref);
      await h.repo.addTryItem(kefir.ref);

      await tester.pumpWidget(
        wrapApp(h, const TryQueuePage(), alwaysUse24HourFormat: true),
      );
      await settleDatabase(tester);

      expect(find.text('Йогурт'), findsOneWidget);
      expect(find.text('Кефир'), findsOneWidget);
      expect(find.textContaining('Reminder from 19:00 to 21:00'), findsOneWidget);

      // The coordinator scheduled one daily inexact reminder at the window start.
      expect(h.reminders.scheduleCalls, greaterThanOrEqualTo(1));
      expect(h.reminders.lastStartMinutes, 19 * 60);
      expect(h.reminders.lastEndMinutes, 21 * 60);

      // Visible buttons: rate and remove on each row, no hidden swipe required.
      expect(find.byTooltip('Rate'), findsNWidgets(2));
      expect(find.byTooltip('Remove'), findsNWidgets(2));

      // Tap "Remove" on kefir: the product leaves the queue without a verdict.
      final Finder kefirTile = find.ancestor(
        of: find.text('Кефир'),
        matching: find.byType(ListTile),
      );
      await tester.tap(find.descendant(of: kefirTile, matching: find.byTooltip('Remove')));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.text('Кефир'), findsNothing);
      expect((await repoTryItems(tester, h)).map((TryEntry t) => t.productRef).toList(), <String>[yogurt.ref]);

      // Tap the remaining item → card opens in the group space.
      await tester.tap(find.text('Йогурт'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.byType(ProductCardScreen), findsOneWidget);

      // One-tap verdict removes the product from the queue.
      await tester.tap(find.text('Buy'));
      await settleDatabase(tester);
      final List<TryEntry> items = await repoTryItems(tester, h);
      expect(items.single.productRef, yogurt.ref);
      expect(items.single.status, TryStatus.done);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.text('The queue is empty'), findsOneWidget);
      expect(find.text('Йогурт'), findsNothing);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('reminder text follows the app language: Russian and English', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      tester.platformDispatcher.localeTestValue = const Locale('ru');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final TestHarness ru = TestHarness();
      addTearDown(ru.close);
      await ru.onboard(withFamily: false);
      final Product yogurtRu = await ru.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await ru.repo.addTryItem(yogurtRu.ref);

      await tester.pumpWidget(wrapApp(ru, const TryQueuePage()));
      await settleDatabase(tester);
      expect(ru.reminders.lastStartMinutes, 19 * 60);
      expect(ru.reminders.lastTitle, 'Что нового попробовать?');
      expect(ru.reminders.lastBody, contains('«На пробу»'));
      expect(ru.reminders.lastChannelName, 'Напоминания о дегустации');

      // The in-app language setting overrides the device language everywhere,
      // including already scheduled reminder texts.
      await ru.repo.setSetting(SettingKeys.appLanguage, 'en');
      await settleDatabase(tester);
      expect(ru.reminders.lastTitle, 'Anything new to try?');
      expect(ru.reminders.lastChannelName, 'Tasting reminders');
      await unmountApp(tester);

      tester.platformDispatcher.localeTestValue = const Locale('en');
      final TestHarness en = TestHarness();
      addTearDown(en.close);
      await en.onboard(withFamily: false);
      final Product yogurtEn = await en.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await en.repo.addTryItem(yogurtEn.ref);

      await tester.pumpWidget(wrapApp(en, const TryQueuePage()));
      await settleDatabase(tester);
      expect(en.reminders.lastStartMinutes, 19 * 60);
      expect(en.reminders.lastTitle, 'Anything new to try?');
      expect(en.reminders.lastBody, contains('“To try”'));
      expect(en.reminders.lastChannelName, 'Tasting reminders');
      await unmountApp(tester);
    });

    testWidgets('blocked notifications: the queue still works and the banner is honest', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      h.reminders.enabled = false;
      await h.onboard(withFamily: false);
      final Product yogurt = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await h.repo.addTryItem(yogurt.ref);

      await tester.pumpWidget(wrapApp(h, const TryQueuePage()));
      await settleDatabase(tester);

      expect(find.text('Йогурт'), findsOneWidget);
      expect(
        find.textContaining('Notifications are blocked'),
        findsOneWidget,
      );
      expect(h.reminders.scheduleCalls, 0);

      await unmountApp(tester);
    });

    testWidgets('reminders disabled in settings: no schedule, honest banner', (WidgetTester tester) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      await h.repo.setSetting(SettingKeys.reminderEnabled, '0');
      final Product yogurt = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await h.repo.addTryItem(yogurt.ref);

      await tester.pumpWidget(wrapApp(h, const TryQueuePage()));
      await settleDatabase(tester);

      expect(find.text('Reminders are off — the queue works, but we won’t remind you.'), findsOneWidget);
      expect(h.reminders.scheduleCalls, 0);
      expect(h.reminders.cancelCalls, greaterThanOrEqualTo(1));

      await unmountApp(tester);
    });
  });
}
