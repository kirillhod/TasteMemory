import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/scanner/application/scanner_providers.dart';
import 'features/scanner/presentation/scanner_screen.dart';
import 'l10n/generated/app_localizations.dart';

/// Picks the UI language: the device language when MyTaste supports it
/// (ru, en), otherwise Russian — the default locale of the product.
Locale resolveAppLocale(
  Locale? deviceLocale,
  Iterable<Locale> supportedLocales,
) {
  if (deviceLocale != null) {
    for (final Locale supported in supportedLocales) {
      if (supported.languageCode == deviceLocale.languageCode) {
        return supported;
      }
    }
  }
  return const Locale('ru');
}

class MyTasteApp extends ConsumerWidget {
  const MyTasteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Instantiate the camera metrics tracker at app start: it listens to the
    // scanner controller from the first frame (warm camera, warm-up timing).
    ref.watch(cameraMetricsProvider);

    return MaterialApp(
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      localeResolutionCallback: resolveAppLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const ScannerScreen(),
    );
  }
}
