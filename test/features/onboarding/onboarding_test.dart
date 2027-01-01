import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/features/group/create_group_screen.dart';
import 'package:tastememory/features/group/group_start_screen.dart';
import 'package:tastememory/features/group/invite_screen.dart';
import 'package:tastememory/features/group/join_qr_screen.dart';
import 'package:tastememory/features/onboarding/onboarding_screen.dart';

import '../../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('"Just me" walks the two steps in exactly 2 taps and never asks for notifications', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Your taste memory'), findsOneWidget);
    expect(find.textContaining('Even offline.'), findsOneWidget);
    expect(find.text('Scan a barcode in a store'), findsOneWidget);
    expect(find.text('Tap Buy, Never or Neutral'), findsOneWidget);
    expect(find.text('See what your group thinks — offline too'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Who is this base for?'), findsOneWidget);
    expect(find.text('Just me'), findsOneWidget);
    expect(find.text('With a group'), findsOneWidget);
    expect(find.text('Import backup'), findsOneWidget);

    await tester.tap(find.text('Just me'));
    await tester.pumpAndSettle();

    expect(await h.repo.isOnboarded(), isTrue);
    expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'personal');
    expect(await h.repo.getSetting(SettingKeys.reminderEnabled), '1');
    expect(await h.repo.getSetting(SettingKeys.reminderStartMinute), '1140');
    expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '1260');
    expect((await h.repo.myProfile())!.name, 'Me');
    expect(await h.repo.readManifest(), isNull);
    expect(h.reminders.scheduleCalls, 0);
    expect(h.reminders.requestCalls, 0);
    expect(h.files.exportedNames, isEmpty);
  });

  testWidgets('"Skip" works from the first step and defaults to solo', (WidgetTester tester) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(await h.repo.isOnboarded(), isTrue);
    expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'personal');
    expect(h.reminders.requestCalls, 0);
  });

  testWidgets('"With a group" opens the group start screen with create and join choices', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('With a group'));
    await tester.pumpAndSettle();

    expect(await h.repo.isOnboarded(), isTrue);
    expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'group');
    expect(await h.repo.readManifest(), isNull);
    expect(find.byType(GroupStartScreen), findsOneWidget);
    expect(find.text('Create a group'), findsOneWidget);
    expect(find.text('Join a group'), findsOneWidget);

    await tester.tap(find.text('Create a group'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateGroupScreen), findsOneWidget);
    expect(find.text('New group'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('"With a group" → create keeps the invite on top and removes the start screen', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('With a group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create a group'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateGroupScreen), findsOneWidget);

    await tester.tap(find.text('Create and show invite'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('I understand that this data will be available to the group members'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(InviteScreen), findsOneWidget);
    expect(find.byType(GroupStartScreen), findsNothing);
    expect(find.byType(CreateGroupScreen), findsNothing);
    expect(await h.repo.readManifests(), hasLength(1));

    // Back from the invite lands below the onboarding start route, not on the
    // "Create / Join" chooser again.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(InviteScreen), findsNothing);
    expect(find.byType(GroupStartScreen), findsNothing);
    expect(await h.repo.readManifests(), hasLength(1));
    await unmountApp(tester);
  });

  testWidgets('"With a group" → join opens the join screen', (WidgetTester tester) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('With a group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join a group'));
    await tester.pumpAndSettle();

    expect(find.byType(JoinQrScreen), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('leaving the group start without a group falls back to Personal', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('With a group'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupStartScreen), findsOneWidget);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();

    expect(find.byType(GroupStartScreen), findsNothing);
    expect(await h.repo.readManifest(), isNull);
    expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'personal');
    expect(await h.repo.getSetting(SettingKeys.activeSpace), 'personal');
    await unmountApp(tester);
  });

  testWidgets('onboarding can import a personal backup and restores its saved profile (ADR-048)', (
    WidgetTester tester,
  ) async {
    final TestHarness oldPhone = TestHarness();
    addTearDown(oldPhone.close);
    oldPhone.deviceIdentity.androidIdValue = 'old-phone';
    await oldPhone.repo.completeOnboarding(name: 'Алиса', emoji: '🦊', withFamily: false);
    final Product product = await oldPhone.repo.createManualProduct(name: 'Суп');
    await oldPhone.repo.putVerdict(
      productRef: product.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      note: 'домашний',
    );
    final ExportBundle backup = await oldPhone.repo.buildPersonalBackupBundle();
    final String oldId = await oldPhone.myId();

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    h.deviceIdentity.androidIdValue = 'new-phone';
    h.files.nextImportContent = encodeExportBundle(backup);
    h.files.nextImportName = 'tastememory-personal-backup-20261225-1200.json';
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Import backup'), findsOneWidget);

    await tester.tap(find.text('Import backup'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Import preview'), findsOneWidget);
    expect(find.textContaining('Personal backup'), findsOneWidget);

    await tester.tap(find.text('Import'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Import complete'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(await h.repo.isOnboarded(), isTrue);
    expect(await h.myId(), oldId);
    final AuthorProfile me = (await h.repo.myProfile())!;
    expect(me.name, 'Алиса');
    expect(me.emoji, '🦊');
    final List<Verdict> verdicts = await repoVerdicts(tester, h);
    expect(verdicts.single.note, 'домашний');
    expect(verdicts.single.authorId, oldId);
    expect(verdicts.single.space, Space.personal);

    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('onboarding import refuses a group export (personal backup only, ADR-048)', (
    WidgetTester tester,
  ) async {
    final TestHarness oldPhone = TestHarness();
    addTearDown(oldPhone.close);
    await oldPhone.repo.completeOnboarding(name: 'Алиса', emoji: '🙂', withFamily: true);
    await oldPhone.repo.createGroup(name: 'Семья');
    final ExportBundle groupExport = await oldPhone.repo.buildGroupExportBundle();

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    h.files.nextImportContent = encodeExportBundle(groupExport);
    h.files.nextImportName = 'tastememory-group-20261225-1200.json';
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import backup'));
    await tester.pumpAndSettle();

    expect(find.text('Import is not possible'), findsOneWidget);
    expect(find.textContaining('First-launch import needs a personal TasteMemory backup'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(await h.repo.isOnboarded(), isFalse);
    expect(await h.repo.myProfile(), isNull);
    await unmountApp(tester);
  });

  testWidgets('onboarding steps scroll at 200% text and Back returns to the previous step', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Who is this base for?'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Your taste memory'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('With a group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('With a group'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupStartScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmountApp(tester);
  });

  testWidgets('English onboarding creates the profile with the localized default name', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(
      wrapApp(h, const OnboardingScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your taste memory'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Just me'));
    await tester.pumpAndSettle();

    expect((await h.repo.myProfile())!.name, 'Me');
    await unmountApp(tester);
  });
}
