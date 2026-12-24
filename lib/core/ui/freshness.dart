import '../../l10n/generated/app_localizations.dart';

/// Relative "when did we last receive data from this author" text used in the
/// family panel. `null` means no data has arrived yet.
String formatFreshness(AppLocalizations l10n, DateTime? at, DateTime now) {
  if (at == null) {
    return l10n.freshnessUnknown;
  }
  final Duration diff = now.toUtc().difference(at.toUtc());
  if (diff.isNegative || diff.inMinutes < 1) {
    return l10n.freshnessNow;
  }
  if (diff.inMinutes < 60) {
    return l10n.freshnessMinutes(diff.inMinutes);
  }
  if (diff.inHours < 24) {
    return l10n.freshnessHours(diff.inHours);
  }
  return l10n.freshnessDays(diff.inDays);
}
