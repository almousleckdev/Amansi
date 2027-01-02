import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/bookings/data/table_choice.dart';

import '../../support/test_party.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Finder button(String label) => find.widgetWithText(AmansiButton, label).last;

  Finder field(String label) => find.byWidgetPredicate((widget) => widget is AmansiTextField && widget.label == label);

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> openBookings(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 2200);
    addTearDown(tester.view.reset);
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text('Réservations'));
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  TableChoice choice(int number, {bool proposed = false}) => TableChoice(
    table: BookingTable(id: 'table-$number', number: number, seats: 25),
    free: true,
    proposed: proposed,
  );

  testWidgets('the restaurant answers a party with its proposal', (tester) async {
    app.parties
      ..parties = [testParty('p-1')]
      ..choices = [choice(1, proposed: true), choice(2, proposed: true), choice(3)];
    await openBookings(tester);
    await tap(tester, find.text('Awa Traoré'));

    for (final text in ['Place pour danser', 'Gâteau', '7e visite chez vous']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(tester.widget<AmansiButton>(button('Envoyer la proposition')).onPressed, isNull);
    await tester.enterText(field('Prix par personne'), '7500');
    await tester.enterText(field('Ce qui est compris'), 'Riz au gras et boissons');
    await tester.pumpAndSettle();
    await tap(tester, button('Envoyer la proposition'));

    expect(app.parties.offers.single.toJson(), {
      'time': '19:00',
      'included': 'Riz au gras et boissons',
      'pricePerPersonMinorUnits': 7500,
      'wholeAddress': false,
      'tableIds': ['table-1', 'table-2'],
    });
    expect(find.text('Réponse attendue du client'), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('the whole restaurant is kept without naming a table', (tester) async {
    app.parties
      ..parties = [testParty('p-1')]
      ..choices = [choice(1, proposed: true)];
    await openBookings(tester);
    await tap(tester, find.text('Awa Traoré'));
    await tap(tester, find.byType(AmansiSwitch));
    await tester.enterText(field('Ce qui est compris'), 'Tout le menu');
    await tester.pumpAndSettle();
    await tap(tester, button('Envoyer la proposition'));

    expect(app.parties.offers.single.wholeAddress, isTrue);
    expect(app.parties.offers.single.tableIds, isEmpty);
    await letMessageGo(tester);
  });

  testWidgets('a refusal gives a reason and the request leaves the list', (tester) async {
    app.parties.parties = [testParty('p-1')];
    await openBookings(tester);
    await tap(tester, find.text('Awa Traoré'));
    await tap(tester, button('Refuser'));
    await tap(tester, find.text('Nous sommes complets'));
    await tap(tester, button('Refuser'));

    expect(app.parties.declined, {'p-1': 'Nous sommes complets'});
    expect(find.text('Demandes de fête'), findsNothing);
    await letMessageGo(tester);
  });

  testWidgets('the extras are written, priced and saved', (tester) async {
    app.bookingSetup.extras = [
      const ExtraOffer(
        id: 'e-1',
        name: 'Gâteau',
        price: MoneyDto(amountMinorUnits: 10000, currency: 'XOF'),
        daysAhead: 2,
      ),
    ];
    await openBookings(tester);
    await tap(tester, find.text('Réglages'));
    await tap(tester, find.text('Extras pour les fêtes'));
    expect(find.text('Gâteau'), findsOneWidget);

    await tap(tester, button('Ajouter un extra'));
    expect(tester.widget<AmansiButton>(button('Enregistrer')).onPressed, isNull);
    await tester.enterText(field('Nom').last, 'Chanson');
    await tester.pumpAndSettle();
    await tap(tester, button('Enregistrer'));

    expect(app.bookingSetup.extras.map((extra) => extra.toJson()), [
      {'id': 'e-1', 'name': 'Gâteau', 'priceMinorUnits': 10000, 'daysAhead': 2},
      {'name': 'Chanson', 'priceMinorUnits': 0, 'daysAhead': 0},
    ]);
    await letMessageGo(tester);
  });

  testWidgets('an extra is removed', (tester) async {
    app.bookingSetup.extras = [
      const ExtraOffer(
        id: 'e-1',
        name: 'Gâteau',
        price: MoneyDto(amountMinorUnits: 0, currency: 'XOF'),
      ),
    ];
    await openBookings(tester);
    await tap(tester, find.text('Réglages'));
    await tap(tester, find.text('Extras pour les fêtes'));
    await tap(tester, find.text('Retirer'));
    await tap(tester, button('Enregistrer'));

    expect(app.bookingSetup.extras, isEmpty);
    await letMessageGo(tester);
  });
}
