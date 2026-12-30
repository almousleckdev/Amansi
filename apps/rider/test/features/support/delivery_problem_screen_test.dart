import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/support/presentation/screens/delivery_problem_screen.dart';

import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;
  late int supportOpened;

  setUp(() {
    app = RiderTestApp();
    supportOpened = 0;
  });

  Future<void> open(WidgetTester tester, {required bool hasBeenPickedUp}) => app.pump(
    tester,
    DeliveryProblemScreen(
      deliveryId: 'delivery-1',
      hasBeenPickedUp: hasBeenPickedUp,
      onContactSupport: () => supportOpened++,
    ),
  );

  testWidgets('on the way to the customer it lists the customer problems', (tester) async {
    await open(tester, hasBeenPickedUp: true);

    for (final text in ['Client injoignable', 'Adresse incorrecte', 'Accès impossible', 'Commande abîmée']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Problème restaurant'), findsNothing);
  });

  testWidgets('before pickup it lists the restaurant problem instead', (tester) async {
    await open(tester, hasBeenPickedUp: false);

    expect(find.text('Problème restaurant'), findsOneWidget);
    expect(find.text('Client injoignable'), findsNothing);
    expect(find.text('Accident / Urgence'), findsOneWidget);
  });

  testWidgets('a report names the problem and carries the delivery', (tester) async {
    await open(tester, hasBeenPickedUp: true);

    await tester.tap(find.text('Adresse incorrecte'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Le repère est de l\'autre côté du pont');
    await tester.pump();
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle();

    expect(app.support.reports.single, contains('Adresse incorrecte: Le repère est de l\'autre côté du pont'));
    expect(app.support.reports.single, contains('delivery-1'));
  });

  testWidgets('support can be reached from the menu', (tester) async {
    await open(tester, hasBeenPickedUp: true);

    await tester.tap(find.text('Contacter le support'));

    expect(supportOpened, 1);
  });
}
