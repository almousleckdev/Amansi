import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/restaurant/data/location_status.dart';
import 'package:vendor_app/features/restaurant/data/opening_day.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_location.dart';

void main() {
  RestaurantLocation opening(Map<int, (int, int)> hours) => RestaurantLocation(
    id: '1',
    name: 'Badala',
    status: LocationStatus.open,
    openingDays: [
      for (final day in OpeningDay.wholeWeek)
        switch (hours[day.weekday]) {
          null => day.copyWith(isOpen: false),
          (final opensAt, final closesAt) => day.copyWith(opensAt: opensAt, closesAt: closesAt),
        },
    ],
  );

  DateTime monday(int hour, [int minute = 0]) => DateTime.utc(2026, 12, 28, hour, minute);

  final daytime = opening({DateTime.monday: (480, 1320)});
  final overnight = opening({DateTime.sunday: (1080, 120), DateTime.monday: (1080, 120)});

  test('the opening minute is open and the closing minute is not', () {
    expect(daytime.closingTimeAt(monday(7, 59)), isNull);
    expect(daytime.closingTimeAt(monday(8)), 1320);
    expect(daytime.closingTimeAt(monday(21, 59)), 1320);
    expect(daytime.closingTimeAt(monday(22)), isNull);
  });

  test('a night that runs past midnight stays open until the morning closing time', () {
    expect(overnight.closingTimeAt(monday(1, 59)), 120);
    expect(overnight.closingTimeAt(monday(2)), isNull);
    expect(overnight.closingTimeAt(monday(18)), 120);
  });

  test('the next opening is later today, another day, or the same day next week', () {
    expect(daytime.nextOpeningAfter(monday(6))?.weekday, DateTime.monday);
    expect(daytime.opensLaterToday(monday(6)), isTrue);
    expect(daytime.nextOpeningAfter(monday(23))?.weekday, DateTime.monday);
    expect(daytime.opensLaterToday(monday(23)), isFalse);
    expect(opening({DateTime.wednesday: (480, 1320)}).nextOpeningAfter(monday(6))?.weekday, DateTime.wednesday);
    expect(opening(const {}).nextOpeningAfter(monday(6)), isNull);
  });

  test('a closed restaurant cannot be paused, as on the server', () {
    expect(LocationStatus.closed.choices, [LocationStatus.open, LocationStatus.closed]);
    expect(LocationStatus.open.choices, LocationStatus.values);
    expect(LocationStatus.paused.choices, LocationStatus.values);
  });
}
