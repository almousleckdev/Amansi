import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_hero_card.dart';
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
