import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/formatting/distance_format.dart';
import 'package:rider_app/core/formatting/duration_format.dart';

void main() {
  test('kilometres use the locale decimal separator and one decimal', () {
    expect(formatKilometers(2.4, 'fr'), '2,4');
    expect(formatKilometers(2.4, 'en'), '2.4');
    expect(formatKilometers(0.05, 'fr'), '0,1');
  });

  group('hours and minutes', () {
    test('splits a duration and pads the minutes', () {
      final value = HoursAndMinutes.of(const Duration(hours: 2, minutes: 5));

      expect(value.hours, 2);
      expect(value.minutes, 5);
      expect(value.paddedMinutes, '05');
    });

    test('keeps long days as hours', () {
      expect(HoursAndMinutes.of(const Duration(hours: 26, minutes: 59)).hours, 26);
      expect(HoursAndMinutes.of(Duration.zero).paddedMinutes, '00');
    });
  });
}
