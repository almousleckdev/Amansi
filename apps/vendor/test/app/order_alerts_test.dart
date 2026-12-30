import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/session/session_controller.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/orders/presentation/screens/order_details_screen.dart';
import 'package:vendor_app/features/orders/presentation/screens/orders_page.dart';

import '../support/test_orders.dart';
import '../support/vendor_test_app.dart';

void main() {
  const poll = Duration(seconds: 5);
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> pass(WidgetTester tester, Duration duration) async {
    for (var left = duration; left > Duration.zero; left -= poll) {
      app.now = app.now.add(poll);
      await tester.pump(poll);
    }
    await tester.pump();
  }

  Future<void> arrive(WidgetTester tester, PushTap push) async {
    app.push.arrivalController.add(push);
    await tester.pumpAndSettle();
  }

  Future<void> tapAlert(WidgetTester tester, PushTap push) async {
    app.push.tapController.add(push);
    await tester.pumpAndSettle();
  }

  void moveApp(WidgetTester tester, List<AppLifecycleState> states) {
    app.inForeground = states.last == AppLifecycleState.resumed;
    states.forEach(tester.binding.handleAppLifecycleStateChanged);
  }

  void leaveApp(WidgetTester tester) =>
      moveApp(tester, const [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);

  void comeBack(WidgetTester tester) =>
      moveApp(tester, const [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);

  testWidgets('the phone is registered once the restaurant is open and forgotten at logout', (tester) async {
    await app.open(tester);
    expect(app.pushTokens.calls, [startsWith('register:token-1')]);

    await ProviderScope.containerOf(tester.element(find.byType(OrdersPage))).read(sessionProvider.notifier).signOut();
    await tester.pumpAndSettle();

    expect(app.pushTokens.calls.last, 'unregister');
    expect(app.push.deletedTokens, 1);
  });

  testWidgets('a waiting order rings without stopping until it is answered', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    await app.open(tester);

    final ring = app.alerts.shown.single;
    expect(ring.type, 'NEW_ORDER');
    expect(ring.title, 'Nouvelle commande');
    expect(ring.ringFor, const Duration(minutes: 13));

    await pass(tester, const Duration(seconds: 60));
    expect(app.alerts.shown, hasLength(3));

    app.orders.orders = [testOrder('NEW1', status: OrderStatus.accepted)];
    await pass(tester, const Duration(seconds: 60));
    expect(app.alerts.shown, hasLength(3));
    expect(app.alerts.stops, greaterThan(0));
  });

  testWidgets('an order that arrives while the app is open rings', (tester) async {
    await app.open(tester);
    expect(app.alerts.shown, isEmpty);

    app.orders.orders = [testOrder('NEW1')];
    await arrive(tester, const PushTap(type: 'NEW_ORDER', title: 'Nouvelle commande', ringFor: Duration(minutes: 15)));

    expect(app.alerts.shown, hasLength(1));
    expect(find.text('NEW1'), findsOneWidget);
  });

  testWidgets('a second order rings at once', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    await app.open(tester);

    app.orders.orders = [testOrder('NEW1'), testOrder('NEW2')];
    await pass(tester, poll);

    expect(app.alerts.shown, hasLength(2));
  });

  testWidgets('an order whose time is over does not ring', (tester) async {
    app.orders.orders = [testOrder('OLD1', paidAgo: const Duration(minutes: 16))];
    await app.open(tester);
    await pass(tester, const Duration(seconds: 30));

    expect(app.alerts.shown, isEmpty);
  });

  testWidgets('the ring left by a closed app is removed when nothing is waiting', (tester) async {
    await app.open(tester);

    expect(app.alerts.stops, 1);
  });

  testWidgets('the server rings while the app is behind, and the app rings again when it comes back', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    await app.open(tester);

    leaveApp(tester);
    await pass(tester, const Duration(seconds: 60));
    expect(app.alerts.shown, hasLength(1));
    expect(app.alerts.stops, 0);

    comeBack(tester);
    await tester.pump();
    await tester.pump();
    expect(app.alerts.shown, hasLength(2));
  });

  testWidgets('an order answered on the web while the app was behind does not ring on return', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    await app.open(tester);
    leaveApp(tester);
    app.orders.orders = [];

    comeBack(tester);
    await tester.pump();
    await tester.pump();

    expect(app.alerts.shown, hasLength(1));
    expect(app.alerts.stops, 1);
  });

  testWidgets('a suspended restaurant stops ringing', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    await app.open(tester);
    app.account.account = const VendorAccount(
      staffId: 'awa',
      businessName: 'Chez Awa',
      status: BusinessStatus.suspended,
    );

    leaveApp(tester);
    comeBack(tester);
    await tester.pumpAndSettle();
    final rung = app.alerts.shown.length;
    await pass(tester, const Duration(seconds: 60));

    expect(find.byType(OrdersPage), findsNothing);
    expect(app.alerts.shown, hasLength(rung));
    expect(app.alerts.stops, greaterThan(0));
  });

  testWidgets('touching the alert opens its order', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    await app.open(tester);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();

    await tapAlert(tester, const PushTap(type: 'NEW_ORDER', orderId: 'id-NEW1'));
    expect(find.byType(OrderDetailsScreen), findsOneWidget);

    await tapAlert(tester, const PushTap(type: 'NEW_ORDER', orderId: 'id-NEW1'));
    expect(find.byType(OrderDetailsScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('touching the alert without network still shows the orders', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    await app.open(tester);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    app.orders.fetchFailure = const ApiException(kind: ApiErrorKind.network);

    await tapAlert(tester, const PushTap(type: 'NEW_ORDER', orderId: 'id-NEW1'));

    expect(find.byType(OrderDetailsScreen), findsNothing);
    expect(find.text('NEW1'), findsOneWidget);
  });

  testWidgets('a cancellation is shown as a normal alert', (tester) async {
    await app.open(tester);

    await arrive(tester, const PushTap(type: 'ORDER_CANCELLED_BY_CUSTOMER', title: 'Commande annulée'));

    expect(app.alerts.shown.single.rings, isFalse);
  });

  testWidgets('blocked notifications are announced, because orders would stay silent', (tester) async {
    app.push.permission = false;
    await app.open(tester);
    const warning =
        "Les notifications sont bloquées : les commandes ne sonnent pas. Autorisez-les dans les réglages du téléphone.";
    expect(find.text(warning), findsOneWidget);

    app.push.permission = true;
    await pass(tester, poll);
    expect(find.text(warning), findsNothing);
    expect(find.byType(AmansiNavBar), findsOneWidget);
  });
}
