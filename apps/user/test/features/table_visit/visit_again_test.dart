import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/presentation/screens/booking_form_screen.dart';

import '../restaurant/support/fakes.dart';
import 'support/table_harness.dart';
import 'support/test_order_at_table.dart';
import 'support/test_visit.dart';

void main() {
  late TableHarness harness;

  setUp(() {
    harness = TableHarness();
    harness.visits.visits.add(
      testVisit(
        orders: [testOrderAtTable('1', status: TableOrderStatus.served, paid: true)],
        people: 4,
        paid: 5500,
        open: false,
      ),
    );
  });

  Future<void> openReceipt(WidgetTester tester) async {
    await harness.openVisit(tester, size: const Size(400, 1600));
    await harness.tap(tester, find.text('Voir le reçu'));
  }

  testWidgets('a table is booked again from the receipt, with the same people', (tester) async {
    await openReceipt(tester);

    await harness.tap(tester, find.text('Réserver à nouveau'));

    final draft = tester.widget<BookingFormScreen>(find.byType(BookingFormScreen)).draft;
    expect(draft.partySize, 4);
    expect(draft.hasAvailableSlot, isFalse);
    await harness.leave(tester);
  });

  testWidgets('a dish no longer sold is left out and named', (tester) async {
    harness.storefront.menu = buildMenu(
      menuGroups: const [],
      uncategorized: [buildProduct(id: 'other')],
    );
    await openReceipt(tester);

    await harness.tap(tester, find.text('Réserver à nouveau'));

    expect(tester.widget<BookingFormScreen>(find.byType(BookingFormScreen)).draft.dishes.isEmpty, isTrue);
    expect(find.text('Plus au menu : Riz au gras'), findsOneWidget);
    await harness.leave(tester);
  });

  testWidgets('a restaurant that stopped taking bookings says so', (tester) async {
    harness.storefront.menu = buildMenu(location: buildLocation(acceptsBookings: false));
    await openReceipt(tester);

    await harness.tap(tester, find.text('Réserver à nouveau'));

    expect(find.byType(BookingFormScreen), findsNothing);
    expect(find.text('Ce restaurant ne prend pas de réservation en ligne pour le moment.'), findsOneWidget);
    await harness.leave(tester);
  });
}
