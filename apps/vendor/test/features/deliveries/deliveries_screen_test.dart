import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/presentation/screens/order_details_screen.dart';

import '../../support/test_deliveries.dart';
import '../../support/test_orders.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    await app.open(tester);
    await tester.tap(find.text('Restaurant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Livraisons'));
    await tester.pumpAndSettle();
  }

  testWidgets('each delivery tells the order, the rider, the place, the distance and the state', (tester) async {
    app.deliveries.deliveries = [
      testDelivery('4F2A'),
      testDelivery('9B1C', status: DeliveryStatus.unassigned, riderFirstName: null, neighborhood: null),
      testDelivery('1111', status: DeliveryStatus.enRouteToCustomer),
      testDelivery('2222', status: DeliveryStatus.dispatchFailed, riderFirstName: null),
    ];
    await open(tester);

    expect(find.text('Commande 4F2A'), findsOneWidget);
    expect(find.text('Moussa'), findsNWidgets(2));
    expect(find.text('Près de la mosquée, Hippodrome'), findsNWidgets(3));
    expect(find.text('Près de la mosquée'), findsOneWidget);
    expect(find.text('2,4 km'), findsNWidgets(4));
    for (final state in ['Livrée', "Recherche d'un livreur", 'En route vers le client', 'Aucun livreur trouvé']) {
      expect(find.text(state), findsOneWidget, reason: state);
    }
  }, variant: bothPlatforms);

  testWidgets('touching a delivery opens its order', (tester) async {
    app.orders.orders = [testOrder('4F2A', status: OrderStatus.delivered)];
    app.deliveries.deliveries = [testDelivery('4F2A')];
    await open(tester);
    await tester.tap(find.text('Commande 4F2A'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderDetailsScreen), findsOneWidget);
  });

  testWidgets('says when there is nothing yet, and a failure can be tried again', (tester) async {
    app.deliveries.failure = const ApiException(kind: ApiErrorKind.network);
    await open(tester);
    app.deliveries.failure = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Aucune livraison'), findsOneWidget);
  });
}
