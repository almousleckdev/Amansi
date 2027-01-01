import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
  testWidgets('the time grid fits a narrow phone', (tester) async {
    await tester.pumpWidget(
      _app(
        BookingTimeSlotGrid(
          slots: [for (var hour = 11; hour <= 22; hour++) buildSlot(hour: hour)],
          selectedStart: null,
          onChoose: (_) {},
        ),
        width: 280,
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
