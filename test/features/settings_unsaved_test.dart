import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/features/settings/backup_settings_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';

import '../support/test_harness.dart';

class _SettingsHost extends StatelessWidget {
  const _SettingsHost();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (BuildContext _) => const SettingsScreen()),
            ),
            child: const Text('Открыть настройки'),
          ),
        ),
      ),
    );
  }
}

void main() {
  setUpTestHarness();

  Future<void> openSettings(WidgetTester tester, TestHarness h) async {
    await tester.pumpWidget(wrapApp(h, const _SettingsHost()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть настройки'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
  }

  testWidgets('settings save is disabled when clean and Back prompts before discarding', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false, name: 'Я');
    await openSettings(tester, h);

    final Finder saveButton = find.widgetWithText(FilledButton, 'Сохранить профиль');
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField).at(0), 'Алиса');
    await tester.pump();
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Есть несохранённые изменения'), findsOneWidget);
    await tester.tap(find.text('Остаться'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Не сохранять'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsNothing);
    expect((await h.repo.myProfile())!.name, 'Я');

    await unmountApp(tester);
  });

  testWidgets('saving a profile clears dirty state and group name edits also guard Back', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true, name: 'Я');
    await h.repo.createGroup(name: 'Семья');
    await openSettings(tester, h);

    await tester.enterText(find.byType(TextField).at(0), 'Алиса');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить профиль'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect((await h.repo.myProfile())!.name, 'Алиса');
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Сохранить профиль')).onPressed, isNull);

    final Finder groupSave = find.widgetWithText(FilledButton, 'Сохранить группу');
    expect(tester.widget<FilledButton>(groupSave).onPressed, isNull);
    await tester.enterText(find.byType(TextField).at(2), 'Друзья');
    await tester.pump();
    expect(tester.widget<FilledButton>(groupSave).onPressed, isNotNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Есть несохранённые изменения'), findsOneWidget);
    await tester.tap(find.text('Остаться'));
    await tester.pumpAndSettle();
    await tester.tap(groupSave);
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect((await h.repo.readManifest())!.name, 'Друзья');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsNothing);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('backup date follows the app locale', (WidgetTester tester) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.setSetting(SettingKeys.lastPersonalBackupAt, '2026-12-01T10:00:00.000Z');

    await tester.pumpWidget(
      wrapApp(h, const SettingsScreen(), locale: const Locale('en')),
    );
    await settleDatabase(tester);
    await tester.tap(find.text('Backup'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    final MaterialLocalizations material = MaterialLocalizations.of(
      tester.element(find.byType(BackupSettingsScreen)),
    );
    final String expected = material.formatCompactDate(
      DateTime.parse('2026-12-01T10:00:00.000Z').toLocal(),
    );
    expect(expected, isNot('01.12.2026'));

    await tester.scrollUntilVisible(
      find.textContaining(expected),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining(expected), findsOneWidget);
    await unmountApp(tester);
  });
}
