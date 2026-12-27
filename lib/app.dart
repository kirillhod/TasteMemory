import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/app_locale.dart';
import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/home_shell.dart';
import 'l10n/generated/app_localizations.dart';

export 'core/l10n/app_locale.dart';

class TasteMemoryApp extends ConsumerWidget {
  const TasteMemoryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Side-effect coordinator: reminds about the try queue (inexact daily
    // notification in the configured evening window).
    ref.watch(reminderCoordinatorProvider);
    // LAN sync node + mDNS discovery run while the active context is a group.
    ref.watch(lanSyncCoordinatorProvider);
    ref.watch(backgroundSyncCoordinatorProvider);
    final bool ready = ref.watch(dataReadyProvider);
    final Object? dataError = ref.watch(dataErrorProvider);
    final bool onboarded = ref.watch(onboardedProvider);
    final String? language = ref.watch(appLanguageProvider);
    final Locale? forcedLocale = language == 'ru' || language == 'en' ? Locale(language!) : null;
    final AppAccent accent = ref.watch(appAccentProvider);
    final ThemeMode themeMode = ref.watch(appThemeModeProvider);

    return MaterialApp(
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(accent: accent),
      darkTheme: AppTheme.dark(accent: accent),
      themeMode: themeMode,
      locale: forcedLocale,
      localeResolutionCallback: resolveAppLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: !ready
          ? (dataError == null
                ? const _SplashScreen()
                : _StartupErrorScreen(onRetry: () => invalidateCoreData(ref)))
          : onboarded
          ? const HomeShell()
          : const OnboardingScreen(),
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  l10n.startupErrorTitle,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.errorGeneric,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.restaurant_menu, size: 56, color: scheme.primary),
            const SizedBox(height: 16),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}
