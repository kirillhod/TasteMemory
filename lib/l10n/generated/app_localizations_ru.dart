// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'MyTaste';

  @override
  String get scannerTitle => 'Сканер';

  @override
  String get spikeBadge => 'Spike · Фаза 0';

  @override
  String get cameraStarting => 'Запуск камеры…';

  @override
  String cameraReadyIn(int ms) {
    return 'Приложение → камера: $ms мс';
  }

  @override
  String get cameraErrorTitle => 'Камера недоступна';

  @override
  String get cameraPermissionDenied =>
      'Нет доступа к камере. Разрешите камеру в настройках или введите код вручную.';

  @override
  String cameraErrorGeneric(String message) {
    return 'Не удалось запустить камеру: $message';
  }

  @override
  String get retry => 'Повторить';

  @override
  String get enterCode => 'Ввести код';

  @override
  String get scanHint => 'Наведите камеру на штрихкод';

  @override
  String get tapToFocusHint => 'Тап по кадру — фокус';

  @override
  String get lastScanTitle => 'Последний скан';

  @override
  String acceptedScans(int count) {
    return 'Принято сканов: $count';
  }

  @override
  String duplicatesSuppressed(int count) {
    return 'Отсечено дублей: $count';
  }

  @override
  String get formatManual => 'Ввод вручную';

  @override
  String get firstDecodePending => 'Первый декод: ожидание…';

  @override
  String cameraToFirstDecode(int ms) {
    return 'Камера → первый декод: $ms мс';
  }

  @override
  String processToFirstDecode(int ms) {
    return 'Старт приложения → первый декод: $ms мс';
  }

  @override
  String get torchOn => 'Фонарик';

  @override
  String get torchOff => 'Выключить фонарик';

  @override
  String zoomPercent(int percent) {
    return 'Зум: $percent%';
  }

  @override
  String get manualEntryTitle => 'Ввод кода вручную';

  @override
  String get manualEntryHint => '8–14 цифр штрихкода';

  @override
  String get manualEntryFormatError => 'Нужно 8, 12, 13 или 14 цифр';

  @override
  String get manualEntryChecksumError => 'Неверная контрольная цифра';

  @override
  String manualEntryValid(String gtin) {
    return 'Контрольная цифра верна · GTIN-14: $gtin';
  }

  @override
  String get cancel => 'Отмена';

  @override
  String get apply => 'Применить';

  @override
  String get benchmarkOpen => 'Замер корзины';

  @override
  String benchmarkTitle(int target) {
    return 'Замер корзины · $target позиций';
  }

  @override
  String benchmarkProgress(int done, int target) {
    return 'Оценено $done из $target';
  }

  @override
  String get benchmarkHintIdle =>
      'Наведите камеру на штрихкод товара, затем нажмите «Начать позицию» и держите телефон неподвижно.';

  @override
  String benchmarkStartPosition(int position) {
    return 'Начать позицию $position';
  }

  @override
  String benchmarkAiming(int position) {
    return 'Идёт позиция $position…';
  }

  @override
  String benchmarkAimElapsed(int ms) {
    return 'Прошло: $ms мс';
  }

  @override
  String benchmarkHit(int position, int ms) {
    return '✓ Позиция $position: распознано за $ms мс';
  }

  @override
  String benchmarkMiss(int position) {
    return '✗ Позиция $position: не распознано';
  }

  @override
  String get benchmarkHintAiming =>
      'Держите телефон неподвижно — идёт поиск кода.';

  @override
  String get benchmarkNotRecognized => 'Не распознано';

  @override
  String benchmarkMissedPositions(String positions) {
    return 'Не распознаны позиции: $positions';
  }

  @override
  String get benchmarkFinish => 'Завершить';

  @override
  String get benchmarkReset => 'Сбросить';

  @override
  String get benchmarkNewRun => 'Новый замер';

  @override
  String get benchmarkSummaryTitle => 'Итоги замера';

  @override
  String benchmarkSummaryHitRate(int hits, int total, String percent) {
    return 'Распознано с первого наведения: $hits из $total ($percent)';
  }

  @override
  String benchmarkSummaryLatency(
    int mean,
    int median,
    int p90,
    int min,
    int max,
  ) {
    return 'Время до декода, мс: среднее $mean, медиана $median, p90 $p90, мин $min, макс $max';
  }

  @override
  String get benchmarkSummaryNoHits =>
      'Нет успешных распознаваний — статистика времени недоступна.';

  @override
  String get benchmarkSummaryEmpty => 'Пока нет ни одной оценённой позиции.';

  @override
  String get benchmarkCopyReport => 'Скопировать отчёт';

  @override
  String get benchmarkReportCopied => 'Отчёт скопирован в буфер обмена';

  @override
  String get benchmarkReportHeader => 'MyTaste · замер корзины';

  @override
  String benchmarkReportHitLine(
    int position,
    int ms,
    String format,
    String code,
  ) {
    return '$position. ✓ $ms мс · $format · $code';
  }

  @override
  String benchmarkReportMissLine(int position) {
    return '$position. ✗ не распознано';
  }
}
