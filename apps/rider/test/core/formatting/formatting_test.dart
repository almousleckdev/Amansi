import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/formatting/distance_format.dart';
import 'package:rider_app/core/formatting/duration_format.dart';
import 'package:rider_app/core/money/money_dto.dart';
import 'package:rider_app/features/dispatch/presentation/widgets/countdown_format.dart';

void main() {
  group('money', () {
    test('formats with the French thousands separator and the currency', () {
      const money = MoneyDto(amountMinorUnits: 7500, currency: 'XOF');

      expect(money.format('fr'), '7\u202f500 XOF');
      expect(money.format('en'), '7,500 XOF');
      expect(const MoneyDto(amountMinorUnits: 0, currency: 'XOF').format('fr'), '0 XOF');
    });

    test('two amounts are equal when the value and the currency are', () {
      expect(
        const MoneyDto(amountMinorUnits: 1, currency: 'XOF'),
        const MoneyDto(amountMinorUnits: 1, currency: 'XOF'),
      );
      expect(
        const MoneyDto(amountMinorUnits: 1, currency: 'XOF') == const MoneyDto(amountMinorUnits: 1, currency: 'USD'),
        isFalse,
      );
    });
  });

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

  test('the countdown shows minutes and seconds', () {
    expect(formatCountdown(const Duration(seconds: 48)), '00:48');
    expect(formatCountdown(const Duration(seconds: 5)), '00:05');
    expect(formatCountdown(Duration.zero), '00:00');
    expect(formatCountdown(const Duration(minutes: 1, seconds: 30)), '01:30');
  });
}
