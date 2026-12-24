import 'dart:ui' show Locale;

/// Picks the UI language: the device language when MyTaste supports it
/// (ru, en), otherwise Russian - the default locale of the product.
///
/// Shared by the widget tree ([MaterialApp.localeResolutionCallback]) and
/// non-widget services such as scheduled notification texts.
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
