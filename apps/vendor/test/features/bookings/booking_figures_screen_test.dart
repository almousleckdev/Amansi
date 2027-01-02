import '../../support/open_restaurant_tile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/bookings/data/booking_figures.dart';

import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  testWidgets('tells who came, how full the room was and the best day', (tester) async {
    await app.openTile(tester, 'Bilan des réservations');

    expect(find.text('214'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^62\s%$')), findsOneWidget);
    expect(find.text('58'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Samedi : 62 personnes'), findsOneWidget);
    expect(find.text('lundi'), findsOneWidget);
    expect(find.text('dimanche'), findsOneWidget);
  }, variant: phones);

  testWidgets('a period without bookings says so', (tester) async {
    app.bookings.bookingFigures = const BookingFigures(
      people: 0,
      arrived: 0,
      cancelled: 0,
      missed: 0,
      peopleByWeekday: [0, 0, 0, 0, 0, 0, 0],
      roomFilledPercent: null,
    );
    await app.openTile(tester, 'Bilan des réservations');
    expect(find.text('Aucune réservation sur cette période'), findsOneWidget);
  });

  testWidgets('fits a small phone with large letters', (tester) async {
    await app.openTile(tester, 'Bilan des réservations', size: const Size(320, 568), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
