import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';

String visitDayWords(AppLocalizations l10n, DateTime visitedAt, DateTime now) {
  final visited = operatingTime(visitedAt);
  final today = operatingTime(now);
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(visited.year, visited.month, visited.day)).inDays;
  return switch (days) {
    <= 0 => l10n.visitToday,
    1 => l10n.visitYesterday,
    _ => l10n.visitOnDay(DateFormat.MMMd(l10n.localeName).format(visited)),
  };
}
