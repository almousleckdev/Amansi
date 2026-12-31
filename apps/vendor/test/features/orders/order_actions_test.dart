import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/presentation/screens/accept_order_screen.dart';
import 'package:vendor_app/features/orders/presentation/screens/order_details_screen.dart';
import 'package:vendor_app/features/orders/presentation/widgets/order_status_card.dart';
import 'package:vendor_app/features/sign_in/presentation/phone_sign_in_screen.dart';

import '../../support/test_orders.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  const messageStays = Duration(seconds: 3);
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(AmansiButton, label).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('accepting asks for the time, then moves the order to the kitchen', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    await tap(tester, 'Accepter');
    expect(find.text('AMS-7K2Q9XHB'), findsOneWidget);
    expect(app.orders.actions, isEmpty);

    await tester.tap(find.text('30 min'));
    await tester.pump();
    await tap(tester, 'Accepter, 30 min');

    expect(app.orders.actions, ['accept 9XHB 30']);
    expect(find.text('Commande acceptée'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byType(AcceptOrderScreen), findsNothing);
    expect(find.text('En cuisine 1'), findsOneWidget);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('the usual time is ready without choosing', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    await tap(tester, 'Accepter');
    await tap(tester, 'Accepter, 15 min');
    await tester.pumpAndSettle();

    expect(app.orders.actions, ['accept 9XHB 15']);
  });

  testWidgets('refusing needs a reason, and tells the customer is refunded', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    await tap(tester, 'Refuser');
    expect(find.text('Refuser la commande 9XHB ?'), findsOneWidget);
    expect(find.textContaining('remboursé en entier'), findsOneWidget);
    await tap(tester, 'Refuser et rembourser');
    expect(app.orders.actions, isEmpty);

    await tester.tap(find.text('Un plat est épuisé'));
    await tester.pump();
    await tap(tester, 'Refuser et rembourser');
    await tester.pumpAndSettle();

    expect(app.orders.actions, ['reject 9XHB Un plat est épuisé']);
    expect(find.text('Aucune nouvelle commande'), findsOneWidget);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('a refusal can be given up', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    await tap(tester, 'Refuser');
    await tap(tester, 'Garder la commande');
    await tester.pumpAndSettle();

    expect(find.text('Refuser la commande 9XHB ?'), findsNothing);
    expect(find.text('9XHB'), findsOneWidget);
    expect(app.orders.actions, isEmpty);
  });

  testWidgets('the kitchen starts an order, then marks it ready', (tester) async {
    app.orders.orders = [testOrder('K7PD', status: OrderStatus.accepted)];
    await app.open(tester);
    await openTab(tester, 'En cuisine 1');
    await tap(tester, 'Commencer la préparation');
    await tester.pumpAndSettle();
    await tap(tester, 'Commande prête');
    await tester.pumpAndSettle();

    expect(app.orders.actions, ['prepare K7PD', 'ready K7PD']);
    expect(find.text('Prêtes 1'), findsOneWidget);
  });

  testWidgets('an accepted order can be cancelled from its details, not once it is cooking', (tester) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    app.orders.orders = [testOrder('K7PD', status: OrderStatus.accepted)];
    await app.open(tester);
    await openTab(tester, 'En cuisine 1');
    await tester.tap(find.text('K7PD'));
    await tester.pumpAndSettle();
    await tap(tester, 'Annuler la commande');
    await tester.tap(find.text('Autre raison'));
    await tester.enterText(find.byType(EditableText), 'Coupure de courant');
    await tester.pump();
    await tap(tester, 'Annuler et rembourser');
    await tester.pumpAndSettle();

    expect(app.orders.actions, ['cancel K7PD Coupure de courant']);
    expect(find.text('Annulée'), findsNWidgets(2));
    expect(find.text('Coupure de courant'), findsOneWidget);
    expect(find.byType(AmansiButton), findsNothing);
  });

  testWidgets('a cooking order has no cancel button', (tester) async {
    app.orders.orders = [testOrder('K7PD', status: OrderStatus.preparing)];
    await app.open(tester);
    await openTab(tester, 'En cuisine 1');
    await tester.tap(find.text('K7PD'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AmansiButton, 'Commande prête'), findsWidgets);
    expect(find.text('Annuler la commande'), findsNothing);
  });

  testWidgets('an order answered on the web closes the accept screen', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    await tap(tester, 'Accepter');
    app.orders.orders = [testOrder('9XHB', status: OrderStatus.accepted)];
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Cette commande n\'attend plus de réponse.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byType(AcceptOrderScreen), findsNothing);
  });

  testWidgets('an answer that came too late refreshes the order', (tester) async {
    app.orders.orders = [testOrder('K7PD', status: OrderStatus.accepted)];
    await app.open(tester);
    await openTab(tester, 'En cuisine 1');
    app.orders
      ..actionFailure = const ApiException(kind: ApiErrorKind.conflict, detail: 'english detail')
      ..orders = [testOrder('K7PD', status: OrderStatus.preparing)];
    await tap(tester, 'Commencer la préparation');

    expect(find.textContaining('vient de changer'), findsOneWidget);
    expect(find.widgetWithText(AmansiButton, 'Commande prête'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('the order stays readable above its buttons', (tester) async {
    app.orders.orders = [testOrder('K7PD', status: OrderStatus.accepted)];
    await app.open(tester);
    await openTab(tester, 'En cuisine 1');
    await tester.tap(find.text('K7PD'));
    await tester.pumpAndSettle();

    final start = tester.getRect(find.widgetWithText(AmansiButton, 'Commencer la préparation').last);
    expect(start.top, greaterThan(tester.getSize(find.byType(OrderDetailsScreen)).height / 2));
    expect(find.byType(OrderStatusCard).hitTestable(), findsOneWidget);
  }, variant: phones);

  testWidgets('a person who may only look has no buttons', (tester) async {
    app.account.account = const VendorAccount(staffId: 'awa', businessName: 'Chez Awa', status: BusinessStatus.active);
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    expect(find.byType(AmansiButton), findsNothing);
  });

  testWidgets('losing the session leaves the order details', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    await tester.tap(find.text('9XHB'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderDetailsScreen), findsOneWidget);

    app.expireSession(tester);
    await tester.pumpAndSettle();

    expect(find.byType(OrderDetailsScreen), findsNothing);
    expect(find.byType(PhoneSignInScreen), findsOneWidget);
  });

  testWidgets('a restaurant suspended meanwhile leaves the order details', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    await tester.tap(find.text('9XHB'));
    await tester.pumpAndSettle();

    app.account.account = const VendorAccount(
      staffId: 'awa',
      businessName: 'Chez Awa',
      status: BusinessStatus.suspended,
    );
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(find.byType(OrderDetailsScreen), findsNothing);
    expect(find.text('Restaurant suspendu'), findsOneWidget);
  });
}
