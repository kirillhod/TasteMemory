import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/features/group/create_family_screen.dart';
import 'package:tastememory/features/onboarding/onboarding_screen.dart';

import '../../support/test_harness.dart';

void main() {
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
    expect(await h.repo.getSetting(SettingKeys.reminderStartHour), '19');
    expect(await h.repo.getSetting(SettingKeys.reminderEndHour), '21');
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
    expect(find.text('Уведомления не разрешены — можно включить позже в настройках'), findsOneWidget);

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
}
