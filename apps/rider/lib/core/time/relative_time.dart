import '../../l10n/generated/app_localizations.dart';

String relativeTime(AppLocalizations l10n, DateTime moment, DateTime now) {
  final elapsed = now.difference(moment);
  if (elapsed.inMinutes < 1) return l10n.timeAgoNow;
  if (elapsed.inHours < 1) return l10n.timeAgoMinutes(elapsed.inMinutes);
  if (elapsed.inDays < 1) return l10n.timeAgoHours(elapsed.inHours);
  return l10n.timeAgoDays(elapsed.inDays);
}
