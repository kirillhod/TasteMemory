import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/files/share_gateway.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/invite.dart';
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

      expect(find.text('Новая группа'), findsOneWidget);
      final List<TextField> fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields[0].controller!.text, 'Группа');
      expect(fields[1].controller!.text, '👥');
      expect(fields[2].controller!.text, 'Я');
      expect(fields[3].controller!.text, '🙂');

      await tester.enterText(find.byType(TextField).at(0), 'Наша семья');
      await tester.enterText(find.byType(TextField).at(1), '🏠');
      await tester.enterText(find.byType(TextField).at(2), 'Кирилл');
      await tester.pump();
      await tester.tap(find.text('Создать и показать приглашение'));
      await tester.pumpAndSettle();

      // D1 "Что увидят другие" is shown to the creator with explicit consent.
      expect(find.text('Что увидят другие'), findsOneWidget);
      expect(find.textContaining('Они НЕ увидят ваши личные вердикты'), findsOneWidget);
      FilledButton confirm() =>
          tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Продолжить'));
      expect(confirm().onPressed, isNull);
      await tester.tap(find.text('Я понимаю, что эти данные станут доступны участникам группы'));
      await tester.pumpAndSettle();
      expect(confirm().onPressed, isNotNull);
      // Nothing is stored before the consent is confirmed.
      expect(await h.repo.readManifest(), isNull);

      await tester.tap(find.widgetWithText(FilledButton, 'Продолжить'));
      await tester.pumpAndSettle();

      final GroupManifest manifest = (await h.repo.readManifest())!;
      expect(manifest.name, 'Наша семья');
      expect(manifest.emoji, '🏠');
      expect(manifest.members.single.name, 'Кирилл');
      expect(manifest.members.single.role, MemberRole.owner);
      expect(manifest.key, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect((await h.repo.myProfile())!.name, 'Кирилл');

      // S6.2: big QR invite.
      expect(find.text('Приглашение в группу'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);

      final String inviteLink = Invite.fromManifest(manifest).toWebUri().toString();
      await tester.tap(find.text('Поделиться'));
      await tester.pumpAndSettle();
      expect(h.share.calls, 1);
      expect(h.share.lastSubject, 'Приглашение в группу');
      expect(h.share.lastText, contains('«Наша семья»'));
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
      await tester.tap(find.text('Скопировать ссылку'));
      await tester.pumpAndSettle();
      expect(find.text('Ссылка скопирована'), findsOneWidget);

      await tester.tap(find.text('Сохранить файл-приглашение'));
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
      expect(find.text('База новой группы'), findsOneWidget);
      expect(find.text('Пустая'), findsOneWidget);
      expect(find.text('Скопировать из «Семья»'), findsOneWidget);
      final List<ChoiceChip> chips =
          tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)).toList();
      expect(chips.first.selected, isTrue);
      expect(chips[1].selected, isFalse);

      await tester.enterText(find.byType(TextField).at(0), 'Друзья');
      await tester.tap(find.text('Скопировать из «Семья»'));
      await tester.pump();
      await tester.tap(find.text('Создать и показать приглашение'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Я понимаю, что эти данные станут доступны участникам группы'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Продолжить'));
      await tester.pumpAndSettle();

      final GroupManifest created = (await h.repo.readManifest())!;
      expect(created.name, 'Друзья');
      expect(created.groupId, isNot(family.groupId));
      expect(created.members, hasLength(1));
      final List<Verdict>? copied = await tester.runAsync(
        () => h.repo.watchVerdictsFor(space: Space.group, groupId: created.groupId).first,
      );
      expect(copied, hasLength(1));
      expect(copied!.single.authorId, (await h.repo.myProfile())!.id);
      expect(copied.single.note, 'моё');
      expect(copied.where((Verdict v) => v.authorId != created.members.single.id), isEmpty);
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
      await tester.tap(find.text('Поделиться'));
      await tester.pumpAndSettle();
      expect(find.text('Не удалось открыть меню «Поделиться»'), findsOneWidget);
      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('family panel: members, roles, freshness, group export excludes personal data', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Я');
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
      expect(find.text('Участники'), findsOneWidget);
      expect(find.text('это вы'), findsOneWidget);
      expect(find.text('владелец'), findsOneWidget);
      expect(find.text('Мама'), findsOneWidget);
      expect(find.text('2 ч назад'), findsOneWidget);

      // Export group (secondary action in the export/import menu) → only
      // group-space data, never personal notes/products.
      await tester.tap(find.byTooltip('Экспорт и импорт'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Экспорт группы'));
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

      // "Синхронизация" opens the real LAN sync screen (fake LAN node in tests).
      await tester.tap(find.text('Синхронизация'));
      await tester.pumpAndSettle();
      expect(find.text('Синхронизация'), findsOneWidget);
      expect(find.textContaining('Пока никого не видно в локальной сети'), findsOneWidget);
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
      await h.onboard(withFamily: true, name: 'Я');
      await h.repo.createGroup(name: 'Семья');

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);

      final QrImageView qr = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qr.size, greaterThanOrEqualTo(140));
      expect(find.text('Приглашение в группу'), findsOneWidget);
      expect(find.text('Синхронизация'), findsOneWidget);
      expect(find.text('Поделиться'), findsNothing);
      expect(find.text('Сохранить файл-приглашение'), findsNothing);
      expect(find.text('Экспорт группы'), findsNothing);
      expect(find.text('Экспорт с фото'), findsNothing);
      expect(find.text('Импорт файла'), findsNothing);

      await tester.tap(find.byTooltip('Другие действия'));
      await tester.pumpAndSettle();
      expect(find.text('Поделиться'), findsOneWidget);
      expect(find.text('Сохранить файл-приглашение'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Экспорт и импорт'));
      await tester.pumpAndSettle();
      expect(find.text('Экспорт группы'), findsOneWidget);
      expect(find.text('Экспорт с фото'), findsOneWidget);
      expect(find.text('Импорт файла'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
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
      expect(find.text('Групповая база'), findsOneWidget);

      await tester.tap(find.text('Импорт файла'));
      await tester.pumpAndSettle();

      // Preview screen: nothing has been written yet.
      expect(find.text('Проверка импорта'), findsOneWidget);
      expect(find.text('Экспорт группы «Чужая группа»'), findsOneWidget);
      expect(find.textContaining('Группа «Чужая группа» будет создана'), findsOneWidget);
      expect(find.textContaining('Новых товаров: 1 · новых вердиктов: 1'), findsOneWidget);
      expect(await h.repo.readManifest(), isNull);

      await tester.tap(find.text('Импортировать'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      expect(find.text('Импорт завершён'), findsOneWidget);
      expect(find.textContaining('Добавлено товаров: 1, вердиктов: 1'), findsOneWidget);
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      // Back on the family page: the group is adopted, me is owner, authorship kept.
      expect(find.byType(ImportPreviewScreen), findsNothing);
      final GroupManifest manifest = (await h.repo.readManifest())!;
      final String me = await h.myId();
      expect(manifest.groupId, 'foreign');
      expect(manifest.memberById(me)!.role, MemberRole.owner);
      expect(manifest.memberById('other')!.role, MemberRole.owner);
      expect(find.text('Участники'), findsOneWidget);
      expect(find.text('Другой'), findsOneWidget);
      final List<Verdict> verdicts = await repoVerdicts(tester, h);
      expect(verdicts.single.authorId, 'other');
      expect(verdicts.single.note, 'огонь');

      await unmountApp(tester);
    });

    testWidgets('import refusal: a newer schema file is rejected honestly and nothing changes', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      h.files.nextImportContent = jsonEncode(<String, Object?>{
        'format': 'tastememory.export',
        'schema_version': 99,
        'export_kind': 'group',
        'exported_at': '2026-12-24T12:00:00.000Z',
      });

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);
      await tester.tap(find.text('Импорт файла'));
      await tester.pumpAndSettle();

      expect(find.text('Импорт невозможен'), findsOneWidget);
      expect(find.textContaining('Файл создан более новой версией TasteMemory'), findsOneWidget);
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();

      expect(await h.repo.readManifest(), isNull);
      expect(await repoProducts(tester, h), isEmpty);
      await unmountApp(tester);
    });

    testWidgets('import refusal: broken JSON is rejected before any preview', (WidgetTester tester) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      h.files.nextImportContent = '{broken json';

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);
      await tester.tap(find.text('Импорт файла'));
      await tester.pumpAndSettle();

      expect(find.text('Импорт невозможен'), findsOneWidget);
      expect(find.textContaining('Файл повреждён или не является экспортом TasteMemory'), findsOneWidget);
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      expect(await h.repo.readManifest(), isNull);

      await unmountApp(tester);
    });
  });

  group('settings (S7)', () {
    testWidgets('profile, reminder window 19-21, permission request, OFF attribution, personal backup', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Я');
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

      await tester.pumpWidget(
        wrapApp(
          h,
          const SettingsScreen(),
          alwaysUse24HourFormat: true,
          overrides: [
            reminderTimePickerProvider.overrideWithValue(h.timePicker.pick),
          ],
        ),
      );
      await settleDatabase(tester);

      // OFF attribution (ODbL) and trust model live on the About sub-page.
      await tester.tap(find.text('О приложении'));
      await tester.pumpAndSettle();
      expect(find.text('Данные о товарах — Open Food Facts'), findsOneWidget);
      expect(find.textContaining('ODbL'), findsWidgets);
      expect(find.text('Модель доверия'), findsOneWidget);
      await tester.tap(find.text('Модель доверия'));
      await tester.pumpAndSettle();
      expect(find.text('Ключ приглашения'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Reminders sub-page: default window 19:00–21:00 from onboarding defaults
      // (minutes from midnight, ADR-055/058).
      await tester.tap(find.text('Напоминания'));
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButton<int>), findsNothing);
      expect(find.byKey(const ValueKey<String>('reminderStartField')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('reminderEndField')), findsOneWidget);
      expect(find.text('с 19:00'), findsOneWidget);
      expect(find.text('до 21:00'), findsOneWidget);

      // Toggle reminders off, then on again (asks for notification permission).
      await tester.tap(find.byType(Switch));
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.reminderEnabled), '0');

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.reminderEnabled), '1');
      expect(h.reminders.requestCalls, 1);

      // Change the window start to 20:00 via the picker.
      h.timePicker.nextTime = const TimeOfDay(hour: 20, minute: 0);
      await tester.tap(find.byKey(const ValueKey<String>('reminderStartField')));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.reminderStartMinute), '${20 * 60}');
      expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '${21 * 60}');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Personal backup sub-page: SAF export contains personal data only.
      await tester.tap(find.text('Резервная копия'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Только JSON (без фото)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Только JSON (без фото)'));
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

    testWidgets('group name can be edited in settings; group id stays stable', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Я');
      final GroupManifest created = await h.repo.createGroup(name: 'Друзья');

      await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
      await settleDatabase(tester);
      expect(find.text('Группа'), findsWidgets);
      expect(find.textContaining('ID группы: ${created.groupId}'), findsOneWidget);
      final List<TextField> fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields, hasLength(4));
      expect(fields[2].controller!.text, 'Друзья');
      expect(fields[3].controller!.text, '👥');

      await tester.enterText(find.byType(TextField).at(2), 'Одноклассники 11А');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Сохранить группу'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      final GroupManifest renamed = (await h.repo.readManifest())!;
      expect(renamed.name, 'Одноклассники 11А');
      expect(renamed.groupId, created.groupId);
      expect(renamed.key, created.key);
      expect(renamed.nameUpdatedAt, isNotNull);
      expect(find.text('Группа сохранена'), findsOneWidget);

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
      await tester.tap(find.text('Оформление'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.text('Язык'), findsOneWidget);
      expect(find.text('Как в системе'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.appLanguage), 'en');

      await tester.tap(find.text('Русский'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.appLanguage), 'ru');

      await tester.tap(find.text('Как в системе'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(await h.repo.getSetting(SettingKeys.appLanguage), 'system');
      await unmountApp(tester);
    });

    testWidgets('profile edit saves name and emoji', (WidgetTester tester) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false, name: 'Я', emoji: '🙂');

      await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
      await settleDatabase(tester);

      await tester.enterText(find.byType(TextField).at(0), 'Кирилл');
      await tester.enterText(find.byType(TextField).at(1), '🧑');
      await tester.tap(find.widgetWithText(FilledButton, 'Сохранить профиль'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      final AuthorProfile me = (await h.repo.myProfile())!;
      expect(me.name, 'Кирилл');
      expect(me.emoji, '🧑');
      await drainSnackBars(tester);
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
      expect(find.textContaining('Напоминаем с 19:00 до 21:00'), findsOneWidget);

      // The coordinator scheduled one daily inexact reminder at the window start.
      expect(h.reminders.scheduleCalls, greaterThanOrEqualTo(1));
      expect(h.reminders.lastStartMinutes, 19 * 60);
      expect(h.reminders.lastEndMinutes, 21 * 60);

      // Visible buttons: rate and remove on each row, no hidden swipe required.
      expect(find.byTooltip('Оценить'), findsNWidgets(2));
      expect(find.byTooltip('Убрать'), findsNWidgets(2));

      // Tap "Убрать" on kefir: the product leaves the queue without a verdict.
      final Finder kefirTile = find.ancestor(
        of: find.text('Кефир'),
        matching: find.byType(ListTile),
      );
      await tester.tap(find.descendant(of: kefirTile, matching: find.byTooltip('Убрать')));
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
      await tester.tap(find.text('Беру'));
      await settleDatabase(tester);
      final List<TryEntry> items = await repoTryItems(tester, h);
      expect(items.single.productRef, yogurt.ref);
      expect(items.single.status, TryStatus.done);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.text('Очередь пуста'), findsOneWidget);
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
        find.textContaining('Уведомления запрещены — напоминаний не будет'),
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

      expect(find.text('Напоминания выключены — очередь работает, но напоминать не будем.'), findsOneWidget);
      expect(h.reminders.scheduleCalls, 0);
      expect(h.reminders.cancelCalls, greaterThanOrEqualTo(1));

      await unmountApp(tester);
    });
  });
}
