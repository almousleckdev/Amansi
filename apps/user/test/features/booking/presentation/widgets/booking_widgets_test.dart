import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_hero_card.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_time_slot_chip.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_time_slot_grid.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../support/fakes.dart';

Widget _app(Widget child, {double width = 360}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: Scaffold(
    body: Center(
      child: SizedBox(width: width, child: child),
    ),
  ),
);

void main() {
  group('BookingHeroCard', () {
    testWidgets('is a light card with the promise, two reassurances and one clear action', (tester) async {
      var booked = 0;
      await tester.pumpWidget(_app(BookingHeroCard(onBook: () => booked++)));
      final l10n = AppLocalizations.of(tester.element(find.byType(BookingHeroCard)));

      expect(find.text(l10n.bookingHeroTitle), findsOneWidget);
      expect(find.text(l10n.bookingHeroSubtitle), findsOneWidget);
      expect(find.text(l10n.bookingHeroPointConfirmed), findsOneWidget);
      expect(find.text(l10n.bookingHeroPointFlexible), findsOneWidget);
      final decoration = tester.widget<Container>(find.byType(Container).first).decoration! as BoxDecoration;
      expect(decoration.color, AmansiColors.surface);

      await tester.tap(find.text(l10n.bookingHeroAction));
      expect(booked, 1);
    });
  });

  group('BookingTimeSlotGrid', () {
    final slots = [
      buildSlot(hour: 12),
      buildSlot(hour: 13),
      buildSlot(hour: 19),
      buildSlot(hour: 20, available: false),
    ];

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
  });

  testWidgets('the hero card and the time grid fit a narrow phone', (tester) async {
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            BookingHeroCard(onBook: () {}),
            BookingTimeSlotGrid(
              slots: [for (var hour = 11; hour <= 22; hour++) buildSlot(hour: hour)],
              selectedStart: null,
              onChoose: (_) {},
            ),
          ],
        ),
        width: 280,
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
