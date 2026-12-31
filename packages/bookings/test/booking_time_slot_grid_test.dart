import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

SlotDto buildSlot({required int hour, bool available = true}) =>
    SlotDto(startsAt: DateTime.utc(2026, 10, 10, hour), available: available, remainingSeats: available ? 8 : 0);

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, child: child)),
  ),
);

void main() {
  final slots = [buildSlot(hour: 12), buildSlot(hour: 13), buildSlot(hour: 19), buildSlot(hour: 20, available: false)];

  testWidgets('lays the times out in evenly sized columns that fill the width', (tester) async {
    await tester.pumpWidget(_app(BookingTimeSlotGrid(slots: slots, selectedStart: null, onChoose: (_) {})));

    final widths = {
      for (final time in ['12:00', '13:00', '19:00', '20:00'])
        tester.getSize(find.widgetWithText(BookingTimeSlotChip, time)).width,
    };
    expect(widths, hasLength(1));
    final first = tester.getTopLeft(find.widgetWithText(BookingTimeSlotChip, '12:00'));
    final last = tester.getTopRight(find.widgetWithText(BookingTimeSlotChip, '20:00'));
    expect(first.dy, last.dy);
    expect(last.dx - first.dx, closeTo(360, 1));
  });

  testWidgets('only the open times can be chosen and the chosen one is marked', (tester) async {
    final chosen = <DateTime>[];
    await tester.pumpWidget(
      _app(
        BookingTimeSlotGrid(
          slots: slots,
          selectedStart: slots[2].startsAt,
          onChoose: (slot) => chosen.add(slot.startsAt),
        ),
      ),
    );

    expect(tester.widget<BookingTimeSlotChip>(find.widgetWithText(BookingTimeSlotChip, '19:00')).selected, isTrue);
    expect(tester.widget<BookingTimeSlotChip>(find.widgetWithText(BookingTimeSlotChip, '12:00')).selected, isFalse);

    await tester.tap(find.text('13:00'));
    await tester.tap(find.text('20:00'));

    expect(chosen, [slots[1].startsAt]);
  });

  testWidgets('keeps a comfortable touch height', (tester) async {
    await tester.pumpWidget(_app(BookingTimeSlotGrid(slots: slots, selectedStart: null, onChoose: (_) {})));

    expect(tester.getSize(find.widgetWithText(BookingTimeSlotChip, '12:00')).height, BookingTimeSlotChip.height);
    expect(BookingTimeSlotChip.height, greaterThanOrEqualTo(40));
  });
}
