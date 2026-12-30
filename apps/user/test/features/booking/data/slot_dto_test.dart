import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/data/slot_dto.dart';

void main() {
  test('parses a slot', () {
    final slot = SlotDto.fromJson({'startsAt': '2026-10-10T19:00:00Z', 'available': false, 'remainingSeats': 0});

    expect(slot.startsAt, DateTime.parse('2026-10-10T19:00:00Z'));
    expect(slot.available, isFalse);
    expect(slot.remainingSeats, 0);
  });
}
