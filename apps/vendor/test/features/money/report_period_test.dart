import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/money/data/period_choice.dart';
import 'package:vendor_app/features/money/data/report_period.dart';

void main() {
  final now = DateTime.utc(2027, 1, 3, 23, 30);

  test('each choice ends today and counts today as a day', () {
    (String, String) range(PeriodChoice choice) {
      final period = choice.endingAt(now);
      return (period.from, period.to);
    }

    expect(range(PeriodChoice.week), ('2026-12-28', '2027-01-03'));
    expect(range(PeriodChoice.thirtyDays), ('2026-12-05', '2027-01-03'));
    expect(range(PeriodChoice.ninetyDays), ('2026-10-06', '2027-01-03'));
    expect(range(PeriodChoice.thisMonth), ('2027-01-01', '2027-01-03'));
  });

  test('a day starts and ends in Mali, wherever the phone is', () {
    final day = ReportPeriod.dayOf(now.toLocal());

    expect((day.from, day.to), ('2027-01-03', '2027-01-03'));
  });
}
