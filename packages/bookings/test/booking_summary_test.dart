import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/booking_test_app.dart';

void main() {
  BookingDto booking(BookingStatus status, {String? reason, int guests = 4, bool unanswered = false}) => BookingDto(
    id: 'b',
    locationId: 'l',
    locationName: 'ACI 2000',
    businessDisplayName: 'Chez Awa',
    startsAt: DateTime.utc(2026, 10, 10, 19),
    partySize: guests,
    occasion: Occasion.birthday,
    contactPhone: '+22370000001',
    status: status,
    reason: reason,
    unanswered: unanswered,
    items: const [
      BookingItemDto(
        productId: 'p',
        productName: 'Riz au gras',
        optionIds: [],
        optionNames: [],
        quantity: 2,
        unitPrice: MoneyDto(amountMinorUnits: 2500, currency: 'XOF'),
        lineTotal: MoneyDto(amountMinorUnits: 5000, currency: 'XOF'),
      ),
    ],
    estimatedTotal: const MoneyDto(amountMinorUnits: 5000, currency: 'XOF'),
    createdAt: DateTime.utc(2026, 10, 4),
  );

  testWidgets('says when, for how many, for what and with which dishes', (tester) async {
    await tester.pumpWidget(
      bookingTestApp(BookingSummary(booking: booking(BookingStatus.pending), detail: 'ACI 2000')),
    );

    expect(find.text('Samedi · 19:00'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('4 personnes · Anniversaire'), findsOneWidget);
    expect(find.text('ACI 2000'), findsOneWidget);
    expect(find.text('En attente de réponse'), findsOneWidget);
    expect(find.textContaining('2 plats'), findsOneWidget);
  });

  testWidgets('a refusal shows its reason, and the dishes can be left out', (tester) async {
    await tester.pumpWidget(
      bookingTestApp(
        BookingSummary(booking: booking(BookingStatus.declined, reason: 'Complet', guests: 1), showDishes: false),
      ),
    );

    expect(find.text('Refusée'), findsOneWidget);
    expect(find.text('Motif : Complet'), findsOneWidget);
    expect(find.text('1 personne · Anniversaire'), findsOneWidget);
    expect(find.textContaining('plats'), findsNothing);
  });

  testWidgets('a request the restaurant never answered is not shown as refused', (tester) async {
    await tester.pumpWidget(bookingTestApp(BookingSummary(booking: booking(BookingStatus.declined, unanswered: true))));

    expect(find.text('Sans réponse'), findsOneWidget);
    expect(find.text('Refusée'), findsNothing);
  });

  testWidgets('speaks English when the app does', (tester) async {
    await tester.pumpWidget(bookingTestApp(BookingSummary(booking: booking(BookingStatus.accepted)), locale: 'en'));

    expect(find.text('Saturday · 19:00'), findsOneWidget);
    expect(find.text('4 guests · Birthday'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
  });

  testWidgets('a long status stays inside a small screen', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(bookingTestApp(BookingSummary(booking: booking(BookingStatus.pending))));

    expect(tester.takeException(), isNull);
  });
}
