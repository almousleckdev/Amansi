import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'report_period.dart';

enum PeriodChoice {
  week(7),
  thirtyDays(30),
  ninetyDays(90),
  thisMonth(null);

  const PeriodChoice(this._days);

  final int? _days;

  ReportPeriod endingAt(DateTime moment) {
    final today = operatingTime(moment);
    final days = _days ?? today.day;
    return ReportPeriod(
      from: formatOperatingDate(DateTime.utc(today.year, today.month, today.day - days + 1)),
      to: formatOperatingDate(today),
    );
  }
}
