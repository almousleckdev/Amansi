import 'package:flutter_test/flutter_test.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

void main() {
  test('shows an instant on the restaurant clock, not the phone clock', () {
    final instant = DateTime.parse('2026-10-10T19:00:00Z');

    final shown = operatingTime(instant);

    expect(shown.hour, 19);
    expect(shown.isUtc, isTrue);
  });

  test('a phone in another time zone still sees the restaurant clock', () {
    final instant = DateTime.parse('2026-10-10T19:00:00+01:00');

    expect(operatingTime(instant).hour, 18);
  });

  test('formats the calendar day the way the backend expects', () {
    expect(formatOperatingDate(DateTime(2026, 10, 4)), '2026-10-04');
    expect(formatOperatingDate(DateTime(2026, 12, 31)), '2026-12-31');
  });

  test('formats a slot time as hours and minutes on the restaurant clock', () {
    expect(formatOperatingTime(DateTime.parse('2026-10-10T08:00:00Z')), '08:00');
    expect(formatOperatingTime(DateTime.parse('2026-10-10T21:00:00Z')), '21:00');
  });

  test('the day of a moment has no hour', () {
    expect(operatingDay(DateTime.utc(2026, 10, 10, 23, 59)), DateTime.utc(2026, 10, 10));
  });
}
