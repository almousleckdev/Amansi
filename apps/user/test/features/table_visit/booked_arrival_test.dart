import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/booking/data/arrival_outcome.dart';
import 'package:user_app/features/booking/data/booking_arrival.dart';
import 'package:user_app/features/restaurant/application/past_dish.dart';
import 'package:user_app/features/restaurant/application/past_dishes.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_menu_screen.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_order_screen.dart';

import '../booking/support/fakes.dart';
import '../restaurant/support/fakes.dart';
import 'support/table_harness.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late TableHarness harness;

  setUp(() => harness = TableHarness());

  BookingItemDto chosen(String productId, String name, {int quantity = 1, List<String> options = const []}) =>
      BookingItemDto(
        productId: productId,
        productName: name,
        optionIds: options,
        optionNames: options,
        quantity: quantity,
        unitPrice: xof(1000),
        lineTotal: xof(1000 * quantity),
      );

  void arriveWith(List<BookingItemDto> items) => harness.bookings.arrival = BookingArrival(
    outcome: ArrivalOutcome.arrived,
    booking: buildBooking(partySize: 4, items: items),
  );

  testWidgets('the dishes chosen while booking wait in the basket at today\'s price', (tester) async {
    arriveWith([chosen('p-1', 'Cheeseburger', quantity: 3), chosen('gone', 'Tiep')]);
    await harness.scan(tester);

    expect(harness.bookings.scanned, ['abc123']);
    expect(find.text('Bienvenue, votre table est prête'), findsOneWidget);
    expect(find.text('Votre arrivée est notée.'), findsOneWidget);
    expect(find.text('Vos 3 plats choisis sont déjà dans votre commande.'), findsOneWidget);
    expect(find.text("Plus au menu aujourd'hui : Tiep"), findsOneWidget);
    await harness.tap(tester, find.text('Voir ma commande'));

    expect(find.byType(TableOrderScreen), findsOneWidget);
    expect(find.textContaining('7\u202f500'), findsWidgets);
    expect(harness.visits.sent, isEmpty);
    await harness.tap(tester, find.text('Commander et payer'));
    expect((harness.visits.partySize, harness.visits.sent.single.total), (4, xof(7500)));
    await harness.leave(tester);
  }, variant: phones);

  testWidgets('without chosen dishes the menu opens', (tester) async {
    arriveWith(const []);
    await harness.scan(tester);
    await harness.tap(tester, find.text('Voir le menu'));

    expect(find.byType(TableMenuScreen), findsOneWidget);
    expect(find.text('Table 5, 4 personnes'), findsOneWidget);
  });

  testWidgets('another table says where mine is and lets me continue', (tester) async {
    harness.bookings.arrival = BookingArrival(
      outcome: ArrivalOutcome.otherTable,
      booking: buildBooking(tables: const [BookingTable(id: 'table-4', number: 4, seats: 4)]),
    );
    await harness.scan(tester);

    expect(find.text('Votre table est la 4.'), findsOneWidget);
    await harness.tap(tester, find.text('Voir le menu'));
    expect(find.byType(TableMenuScreen), findsOneWidget);
  });

  testWidgets('without an account no booking is looked for', (tester) async {
    harness.signedIn = false;
    await harness.scan(tester);

    expect(harness.bookings.scanned, isEmpty);
    expect(find.text('Voir le menu'), findsOneWidget);
  });

  test('a dish whose option is gone is named instead of being changed', () {
    final menu = buildMenu(
      menuGroups: const [],
      uncategorized: [
        buildProduct(optionGroups: [buildSizeGroup()]),
      ],
    );
    final dishes = PastDishes.onTodaysMenu(
      PastDish.ofBooking([
        chosen('p-1', 'Cheeseburger', options: const ['no-longer-there']),
      ]),
      menu,
    );

    expect(dishes.available, isEmpty);
    expect(dishes.missing, ['Cheeseburger']);
  });
}
