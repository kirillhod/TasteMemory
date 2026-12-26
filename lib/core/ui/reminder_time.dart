import 'package:material_ui/material_ui.dart';

/// Picks a wall-clock time for reminders. The default implementation opens
/// Material's dial/keyboard time picker; tests inject a fake (ADR-058).
typedef ReminderTimePicker =
    Future<TimeOfDay?> Function(BuildContext context, {required int initialMinutes});

/// Formats minutes from midnight according to the device 12/24-hour setting.
///
/// Flutter's MaterialLocalizations.formatTimeOfDay falls back to the locale's
/// default format when `alwaysUse24HourFormat` is false, so a 24-hour locale
/// (e.g. Russian) ignores a phone set to 12-hour time. This formatter uses the
/// platform flag directly (ADR-058).
String formatReminderTime(BuildContext context, int minutes) {
  final bool use24 = MediaQuery.alwaysUse24HourFormatOf(context);
  final int minuteOfDay = minutes % (24 * 60);
  final int hour = minuteOfDay ~/ 60;
  final int minute = minuteOfDay % 60;
  final String mm = minute.toString().padLeft(2, '0');
  if (use24) {
    return '${hour.toString().padLeft(2, '0')}:$mm';
  }
  final MaterialLocalizations l10n = MaterialLocalizations.of(context);
  final bool pm = hour >= 12;
  final int hour12 = hour % 12 == 0 ? 12 : hour % 12;
  final String period = pm ? l10n.postMeridiemAbbreviation : l10n.anteMeridiemAbbreviation;
  return '$hour12:$mm $period';
}

/// Opens the Material time picker with arbitrary minute precision, following
/// the device 12/24-hour setting regardless of the app locale.
Future<TimeOfDay?> showReminderTimePicker(
  BuildContext context, {
  required int initialMinutes,
}) {
  final MaterialLocalizations base = MaterialLocalizations.of(context);
  final bool use24 = MediaQuery.alwaysUse24HourFormatOf(context);
  final TimeOfDay initial = TimeOfDay(
    hour: (initialMinutes ~/ 60) % 24,
    minute: initialMinutes % 60,
  );
  return showTimePicker(
    context: context,
    initialTime: initial,
    helpText: base.timePickerDialHelpText,
    cancelText: base.cancelButtonLabel,
    confirmText: base.okButtonLabel,
    errorInvalidText: base.invalidTimeLabel,
    hourLabelText: base.timePickerHourLabel,
    minuteLabelText: base.timePickerMinuteLabel,
    builder: (BuildContext ctx, Widget? child) {
      Widget dialog = MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: use24),
        child: child!,
      );
      if (!use24) {
        // The picker follows the locale's default for 12h unless the locale is
        // one of the 12-hour locales. Override only the picker's locale and
        // pass all visible strings explicitly from the app's localization.
        dialog = Localizations.override(
          context: ctx,
          locale: const Locale('en'),
          child: dialog,
        );
      }
      return dialog;
    },
  );
}
