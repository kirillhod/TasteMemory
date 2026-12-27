import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/core/theme/app_theme.dart';
import 'package:tastememory/features/settings/appearance_settings_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('appearance settings: theme mode and accent palettes persist and apply', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(
      wrapApp(h, const SettingsScreen(), reactiveTheme: true),
    );
    await settleDatabase(tester);
    await tester.tap(find.text('Оформление'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(AppearanceSettingsScreen)),
    );
    expect(container.read(appAccentProvider), AppAccent.forest);
    expect(container.read(appThemeModeProvider), ThemeMode.system);

    await tester.ensureVisible(find.text('Океан'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Океан'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(await h.repo.getSetting(SettingKeys.appAccent), 'ocean');
    expect(container.read(appAccentProvider), AppAccent.ocean);
    expect(find.text('Океан'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(AppearanceSettingsScreen))).colorScheme.primary,
      AppTheme.light(accent: AppAccent.ocean).colorScheme.primary,
    );

    await tester.ensureVisible(find.text('Тёмная'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тёмная'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(await h.repo.getSetting(SettingKeys.appThemeMode), 'dark');
    expect(container.read(appThemeModeProvider), ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(AppearanceSettingsScreen))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('Светлая'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(await h.repo.getSetting(SettingKeys.appThemeMode), 'light');
    expect(
      Theme.of(tester.element(find.byType(AppearanceSettingsScreen))).brightness,
      Brightness.light,
    );

    await unmountApp(tester);
  });

  testWidgets('profile emoji field keeps a single emoji and preview updates', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);
    final Finder emojiField = find.widgetWithText(TextField, 'Эмодзи');
    expect(emojiField, findsOneWidget);
    await tester.enterText(emojiField, '😀😀😀');
    await tester.pump();
    final TextField field = tester.widget<TextField>(emojiField);
    expect(field.controller!.text, '😀');
    // Avatar preview shows the single emoji, not the whole text.
    expect(find.text('😀'), findsWidgets);
    await tester.ensureVisible(find.text('Сохранить профиль'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить профиль'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect((await h.repo.myProfile())!.emoji, '😀');
    await unmountApp(tester);
  });
}
