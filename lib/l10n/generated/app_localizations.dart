import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'MyTaste'**
  String get appTitle;

  /// No description provided for @scannerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сканер'**
  String get scannerTitle;

  /// No description provided for @spikeBadge.
  ///
  /// In ru, this message translates to:
  /// **'Spike · Фаза 0'**
  String get spikeBadge;

  /// No description provided for @cameraStarting.
  ///
  /// In ru, this message translates to:
  /// **'Запуск камеры…'**
  String get cameraStarting;

  /// No description provided for @cameraReadyIn.
  ///
  /// In ru, this message translates to:
  /// **'Приложение → камера: {ms} мс'**
  String cameraReadyIn(int ms);

  /// No description provided for @cameraErrorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Камера недоступна'**
  String get cameraErrorTitle;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к камере. Разрешите камеру в настройках или введите код вручную.'**
  String get cameraPermissionDenied;

  /// No description provided for @cameraErrorGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось запустить камеру: {message}'**
  String cameraErrorGeneric(String message);

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @enterCode.
  ///
  /// In ru, this message translates to:
  /// **'Ввести код'**
  String get enterCode;

  /// No description provided for @scanHint.
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру на штрихкод'**
  String get scanHint;

  /// No description provided for @tapToFocusHint.
  ///
  /// In ru, this message translates to:
  /// **'Тап по кадру — фокус'**
  String get tapToFocusHint;

  /// No description provided for @lastScanTitle.
  ///
  /// In ru, this message translates to:
  /// **'Последний скан'**
  String get lastScanTitle;

  /// No description provided for @acceptedScans.
  ///
  /// In ru, this message translates to:
  /// **'Принято сканов: {count}'**
  String acceptedScans(int count);

  /// No description provided for @duplicatesSuppressed.
  ///
  /// In ru, this message translates to:
  /// **'Отсечено дублей: {count}'**
  String duplicatesSuppressed(int count);

  /// No description provided for @formatManual.
  ///
  /// In ru, this message translates to:
  /// **'Ввод вручную'**
  String get formatManual;

  /// No description provided for @firstDecodePending.
  ///
  /// In ru, this message translates to:
  /// **'Первый декод: ожидание…'**
  String get firstDecodePending;

  /// No description provided for @cameraToFirstDecode.
  ///
  /// In ru, this message translates to:
  /// **'Камера → первый декод: {ms} мс'**
  String cameraToFirstDecode(int ms);

  /// No description provided for @processToFirstDecode.
  ///
  /// In ru, this message translates to:
  /// **'Старт приложения → первый декод: {ms} мс'**
  String processToFirstDecode(int ms);

  /// No description provided for @torchOn.
  ///
  /// In ru, this message translates to:
  /// **'Фонарик'**
  String get torchOn;

  /// No description provided for @torchOff.
  ///
  /// In ru, this message translates to:
  /// **'Выключить фонарик'**
  String get torchOff;

  /// No description provided for @zoomPercent.
  ///
  /// In ru, this message translates to:
  /// **'Зум: {percent}%'**
  String zoomPercent(int percent);

  /// No description provided for @manualEntryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ввод кода вручную'**
  String get manualEntryTitle;

  /// No description provided for @manualEntryHint.
  ///
  /// In ru, this message translates to:
  /// **'8–14 цифр штрихкода'**
  String get manualEntryHint;

  /// No description provided for @manualEntryFormatError.
  ///
  /// In ru, this message translates to:
  /// **'Нужно 8, 12, 13 или 14 цифр'**
  String get manualEntryFormatError;

  /// No description provided for @manualEntryChecksumError.
  ///
  /// In ru, this message translates to:
  /// **'Неверная контрольная цифра'**
  String get manualEntryChecksumError;

  /// No description provided for @manualEntryValid.
  ///
  /// In ru, this message translates to:
  /// **'Контрольная цифра верна · GTIN-14: {gtin}'**
  String manualEntryValid(String gtin);

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get apply;

  /// No description provided for @benchmarkOpen.
  ///
  /// In ru, this message translates to:
  /// **'Замер корзины'**
  String get benchmarkOpen;

  /// No description provided for @benchmarkTitle.
  ///
  /// In ru, this message translates to:
  /// **'Замер корзины · {target} позиций'**
  String benchmarkTitle(int target);

  /// No description provided for @benchmarkProgress.
  ///
  /// In ru, this message translates to:
  /// **'Оценено {done} из {target}'**
  String benchmarkProgress(int done, int target);

  /// No description provided for @benchmarkHintIdle.
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру на штрихкод товара, затем нажмите «Начать позицию» и держите телефон неподвижно.'**
  String get benchmarkHintIdle;

  /// No description provided for @benchmarkStartPosition.
  ///
  /// In ru, this message translates to:
  /// **'Начать позицию {position}'**
  String benchmarkStartPosition(int position);

  /// No description provided for @benchmarkAiming.
  ///
  /// In ru, this message translates to:
  /// **'Идёт позиция {position}…'**
  String benchmarkAiming(int position);

  /// No description provided for @benchmarkAimElapsed.
  ///
  /// In ru, this message translates to:
  /// **'Прошло: {ms} мс'**
  String benchmarkAimElapsed(int ms);

  /// No description provided for @benchmarkHit.
  ///
  /// In ru, this message translates to:
  /// **'✓ Позиция {position}: распознано за {ms} мс'**
  String benchmarkHit(int position, int ms);

  /// No description provided for @benchmarkMiss.
  ///
  /// In ru, this message translates to:
  /// **'✗ Позиция {position}: не распознано'**
  String benchmarkMiss(int position);

  /// No description provided for @benchmarkHintAiming.
  ///
  /// In ru, this message translates to:
  /// **'Держите телефон неподвижно — идёт поиск кода.'**
  String get benchmarkHintAiming;

  /// No description provided for @benchmarkNotRecognized.
  ///
  /// In ru, this message translates to:
  /// **'Не распознано'**
  String get benchmarkNotRecognized;

  /// No description provided for @benchmarkMissedPositions.
  ///
  /// In ru, this message translates to:
  /// **'Не распознаны позиции: {positions}'**
  String benchmarkMissedPositions(String positions);

  /// No description provided for @benchmarkFinish.
  ///
  /// In ru, this message translates to:
  /// **'Завершить'**
  String get benchmarkFinish;

  /// No description provided for @benchmarkReset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get benchmarkReset;

  /// No description provided for @benchmarkNewRun.
  ///
  /// In ru, this message translates to:
  /// **'Новый замер'**
  String get benchmarkNewRun;

  /// No description provided for @benchmarkSummaryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Итоги замера'**
  String get benchmarkSummaryTitle;

  /// No description provided for @benchmarkSummaryHitRate.
  ///
  /// In ru, this message translates to:
  /// **'Распознано с первого наведения: {hits} из {total} ({percent})'**
  String benchmarkSummaryHitRate(int hits, int total, String percent);

  /// No description provided for @benchmarkSummaryLatency.
  ///
  /// In ru, this message translates to:
  /// **'Время до декода, мс: среднее {mean}, медиана {median}, p90 {p90}, мин {min}, макс {max}'**
  String benchmarkSummaryLatency(
    int mean,
    int median,
    int p90,
    int min,
    int max,
  );

  /// No description provided for @benchmarkSummaryNoHits.
  ///
  /// In ru, this message translates to:
  /// **'Нет успешных распознаваний — статистика времени недоступна.'**
  String get benchmarkSummaryNoHits;

  /// No description provided for @benchmarkSummaryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет ни одной оценённой позиции.'**
  String get benchmarkSummaryEmpty;

  /// No description provided for @benchmarkCopyReport.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать отчёт'**
  String get benchmarkCopyReport;

  /// No description provided for @benchmarkReportCopied.
  ///
  /// In ru, this message translates to:
  /// **'Отчёт скопирован в буфер обмена'**
  String get benchmarkReportCopied;

  /// No description provided for @benchmarkReportHeader.
  ///
  /// In ru, this message translates to:
  /// **'MyTaste · замер корзины'**
  String get benchmarkReportHeader;

  /// No description provided for @benchmarkReportHitLine.
  ///
  /// In ru, this message translates to:
  /// **'{position}. ✓ {ms} мс · {format} · {code}'**
  String benchmarkReportHitLine(
    int position,
    int ms,
    String format,
    String code,
  );

  /// No description provided for @benchmarkReportMissLine.
  ///
  /// In ru, this message translates to:
  /// **'{position}. ✗ не распознано'**
  String benchmarkReportMissLine(int position);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
