import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/setting_keys.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/readable_width.dart';
import '../../l10n/generated/app_localizations.dart';
import 'settings_widgets.dart';

/// Settings sub-page: language, theme mode and accent colour.
class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Map<String, String> settings =
        ref.watch(settingsProvider).value ?? const <String, String>{};
    final String rawLanguage = settings[SettingKeys.appLanguage] ?? appLanguageSystem;
    final String language =
        rawLanguage == 'ru' || rawLanguage == 'en' ? rawLanguage : appLanguageSystem;
    final ThemeMode themeMode = ref.watch(appThemeModeProvider);
    final AppAccent currentAccent = ref.watch(appAccentProvider);

    Future<void> setLanguage(String value) =>
        ref.read(repositoryProvider).setSetting(SettingKeys.appLanguage, value);

    Future<void> setThemeMode(ThemeMode mode) {
      final String value = switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      return ref.read(repositoryProvider).setSetting(SettingKeys.appThemeMode, value);
    }

    Future<void> setAccent(AppAccent accent) =>
        ref.read(repositoryProvider).setSetting(SettingKeys.appAccent, accent.id);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsAppearanceSection)),
      body: ReadableWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SettingsSectionTitle(l10n.settingsLanguageSection),
              SettingsChoiceWrap<String>(
                selected: language,
                onSelected: setLanguage,
                options: <SettingsChoiceOption<String>>[
                  SettingsChoiceOption<String>(appLanguageSystem, l10n.languageSystem),
                  SettingsChoiceOption<String>('ru', l10n.languageRussian),
                  SettingsChoiceOption<String>('en', l10n.languageEnglish),
                ],
              ),
              const Divider(height: 32),
              Text(l10n.settingsThemeModeLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              SettingsChoiceWrap<ThemeMode>(
                selected: themeMode,
                onSelected: setThemeMode,
                options: <SettingsChoiceOption<ThemeMode>>[
                  SettingsChoiceOption<ThemeMode>(ThemeMode.system, l10n.themeModeSystem),
                  SettingsChoiceOption<ThemeMode>(ThemeMode.light, l10n.themeModeLight),
                  SettingsChoiceOption<ThemeMode>(ThemeMode.dark, l10n.themeModeDark),
                ],
              ),
              const SizedBox(height: 14),
              Text(l10n.settingsAccentLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final AppAccent accent in AppAccent.values)
                    SettingsAccentChoice(
                      accent: accent,
                      selected: accent == currentAccent,
                      onTap: () => setAccent(accent),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
