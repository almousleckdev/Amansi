import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/application/taken_hours.dart';

SlotDto _slot(int hour, {required bool free}) =>
    SlotDto(startsAt: DateTime.utc(2026, 10, 10, hour), available: free, remainingSeats: free ? 4 : 0);

void main() {
  final morning = DateTime.utc(2026, 10, 10, 8);

  test('the first run of full hours is proposed', () {
    final taken = TakenHours.of([
      _slot(12, free: true),
      _slot(19, free: false),
      _slot(20, free: false),
      _slot(21, free: true),
      _slot(22, free: false),
    ], morning)!;

    expect((taken.from, taken.until), ('19:00', '20:00'));
    expect(taken.hours, ['12:00', '19:00', '20:00', '21:00', '22:00']);
  });

  test('a day with a table at every hour has nothing to wait for', () {
    expect(TakenHours.of([_slot(19, free: true)], morning), isNull);
    expect(TakenHours.of(const [], morning), isNull);
  });

  test('an hour already gone cannot be waited for', () {
    expect(TakenHours.of([_slot(12, free: false)], DateTime.utc(2026, 10, 10, 15)), isNull);
  });
}
