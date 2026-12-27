import 'dart:ui' show Locale;

/// Picks the UI language: the device language when TasteMemory supports it
/// (ru, en), otherwise English - the international fallback.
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
  for (final Locale supported in supportedLocales) {
    if (supported.languageCode == 'en') {
      return supported;
    }
  }
  return const Locale('en');
}

/// Value of `app_language` meaning "follow the device language".
const String appLanguageSystem = 'system';

/// Resolves the effective app language from the in-app setting:
/// 'ru'/'en' force that language, anything else follows the device.
Locale resolveEffectiveLocale(
  String? languageSetting,
  Locale? deviceLocale,
  Iterable<Locale> supportedLocales,
) {
  if (languageSetting == 'ru' || languageSetting == 'en') {
    for (final Locale supported in supportedLocales) {
      if (supported.languageCode == languageSetting) {
        return supported;
      }
    }
    return Locale(languageSetting!);
  }
  return resolveAppLocale(deviceLocale, supportedLocales);
}
