import '../../../l10n/generated/app_localizations.dart';

String describeRelativeTime(AppLocalizations l10n, DateTime moment, DateTime now) {
  final days = now.difference(moment).inDays;
  if (days < 1) return l10n.relativeToday;
  if (days < 7) return l10n.relativeDaysAgo(days);
  if (days < 30) return l10n.relativeWeeksAgo(days ~/ 7);
  if (days < 365) return l10n.relativeMonthsAgo(days ~/ 30);
  return l10n.relativeYearsAgo(days ~/ 365);
}
