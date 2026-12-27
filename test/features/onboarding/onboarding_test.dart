import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/features/group/create_family_screen.dart';
import 'package:tastememory/features/onboarding/onboarding_screen.dart';

import '../../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('onboarding shows the value phrase and walks three steps', (WidgetTester tester) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Ваша память о вкусе'), findsOneWidget);
    expect(find.textContaining('Даже без интернета'), findsOneWidget);

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Что нужно приложению'), findsOneWidget);
    expect(find.text('Камера'), findsOneWidget);
    expect(find.text('Уведомления'), findsOneWidget);

    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    expect(find.text('С кем вести базу?'), findsOneWidget);
    expect(find.text('Только я'), findsOneWidget);
    expect(find.text('С группой'), findsOneWidget);
  });

  testWidgets('"Только я" finishes onboarding in exactly 3 taps, without network or account', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    // Tap 1, tap 2, tap 3.
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Только я'));
    await tester.pumpAndSettle();

    expect(await h.repo.isOnboarded(), isTrue);
    expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'personal');
    expect(await h.repo.getSetting(SettingKeys.reminderEnabled), '1');
    expect(await h.repo.getSetting(SettingKeys.reminderStartMinute), '1140');
    expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '1260');
    expect((await h.repo.myProfile())!.name, 'Я');
    expect(await h.repo.readManifest(), isNull);
    expect(h.reminders.scheduleCalls, 0);
    expect(h.files.exportedNames, isEmpty);
  });

  testWidgets('"Пропустить" works from the first step and defaults to solo', (WidgetTester tester) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();

    expect(await h.repo.isOnboarded(), isTrue);
    expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'personal');
  });

  testWidgets('declining notifications does not block onboarding (honest status shown)', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    h.reminders.permissionResult = false;
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Разрешить уведомления'));
    await tester.pumpAndSettle();

    expect(h.reminders.requestCalls, 1);
    expect(find.text('Уведомления не разрешены — их можно включить позже в настройках'), findsOneWidget);

    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Только я'));
    await tester.pumpAndSettle();

    expect(await h.repo.isOnboarded(), isTrue);
  });

  testWidgets('granting notifications shows the granted status', (WidgetTester tester) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Разрешить уведомления'));
    await tester.pumpAndSettle();

    expect(find.text('Уведомления разрешены'), findsOneWidget);
  });

  testWidgets('"С семьёй" stores the family default and opens family creation', (WidgetTester tester) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('С группой'));
    await tester.pumpAndSettle();

    expect(await h.repo.isOnboarded(), isTrue);
    expect(await h.repo.getSetting(SettingKeys.defaultSpace), 'group');
    expect(await h.repo.readManifest(), isNull);
    expect(find.byType(CreateFamilyScreen), findsOneWidget);
    expect(find.text('Новая группа'), findsOneWidget);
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
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    expect(find.text('Импортировать резервную копию'), findsOneWidget);

    await tester.tap(find.text('Импортировать резервную копию'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Проверка импорта'), findsOneWidget);
    expect(find.textContaining('Личная резервная копия'), findsOneWidget);

    await tester.tap(find.text('Импортировать'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Импорт завершён'), findsOneWidget);
    await tester.tap(find.text('Готово'));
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
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Импортировать резервную копию'));
    await tester.pumpAndSettle();

    expect(find.text('Импорт невозможен'), findsOneWidget);
    expect(find.textContaining('нужна личная резервная копия'), findsOneWidget);
    await tester.tap(find.text('Готово'));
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

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Что нужно приложению'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Ваша память о вкусе'), findsOneWidget);

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    expect(find.text('С кем вести базу?'), findsOneWidget);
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
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Just me'));
    await tester.pumpAndSettle();

    expect((await h.repo.myProfile())!.name, 'Me');
    await unmountApp(tester);
  });
}
