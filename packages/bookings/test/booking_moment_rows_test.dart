import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/booking_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  final today = DateTime.utc(2026, 10, 10);

  SlotDto slot(int hour, {bool available = true}) =>
      SlotDto(startsAt: DateTime.utc(2026, 10, 10, hour), available: available, remainingSeats: available ? 8 : 0);

  Future<void> show(WidgetTester tester, Widget row) => tester.pumpWidget(
    bookingTestApp(row, locale: 'en', platform: debugDefaultTargetPlatformOverride ?? TargetPlatform.android),
  );

  testWidgets('the day opens the date picker of the phone', (tester) async {
    DateTime? chosen;
    await show(tester, BookingDayRow(today: today, selected: today, onChosen: (day) => chosen = day));
    await tester.tap(find.text('Saturday, October 10'));
    await tester.pumpAndSettle();
    final onIphone = debugDefaultTargetPlatformOverride == TargetPlatform.iOS;
    expect(find.byType(CupertinoDatePicker), onIphone ? findsOneWidget : findsNothing);
    expect(find.byType(DatePickerDialog), onIphone ? findsNothing : findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(chosen, today);
  }, variant: phones);

  testWidgets('a day that is already over opens the picker on today', (tester) async {
    DateTime? chosen;
    final yesterday = today.subtract(const Duration(days: 1));
    await show(tester, BookingDayRow(today: today, selected: yesterday, onChosen: (day) => chosen = day));
    await tester.tap(find.byType(BookingDayRow));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(chosen, today);
  }, variant: phones);

  testWidgets('only free hours are offered', (tester) async {
    SlotDto? chosen;
    await show(
      tester,
      BookingHourRow(
        slots: [slot(19), slot(20, available: false), slot(21)],
        selectedStart: null,
        onChosen: (picked) => chosen = picked,
      ),
    );
    await tester.tap(find.text('Choose a time'));
    await tester.pumpAndSettle();
    expect(find.text('20:00'), findsNothing);
    expect(find.text('21:00'), findsOneWidget);
    await tester.tap(find.text(debugDefaultTargetPlatformOverride == TargetPlatform.iOS ? 'OK' : '19:00'));
    await tester.pumpAndSettle();
    expect(chosen?.startsAt, slot(19).startsAt);
  }, variant: phones);

  testWidgets('a day with every hour taken says so and opens nothing', (tester) async {
    await show(
      tester,
      BookingHourRow(slots: [slot(19, available: false)], selectedStart: null, onChosen: (_) => fail('chosen')),
    );
    await tester.tap(find.text('Full that day'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });
}
