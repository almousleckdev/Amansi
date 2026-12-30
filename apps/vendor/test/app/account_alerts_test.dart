import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/presentation/business_status_screen.dart';
import 'package:vendor_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:vendor_app/features/orders/presentation/screens/order_details_screen.dart';
import 'package:vendor_app/features/orders/presentation/screens/orders_page.dart';

import '../support/test_orders.dart';
import '../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  VendorAccount accountThatIs(BusinessStatus status) =>
      VendorAccount(staffId: 'awa', businessName: 'Chez Awa', status: status);

  Future<void> arrive(WidgetTester tester, PushTap push) async {
    app.push.arrivalController.add(push);
    await tester.pumpAndSettle();
  }

  Future<void> tapAlert(WidgetTester tester, PushTap push) async {
    app.push.tapController.add(push);
    await tester.pumpAndSettle();
  }

  int selectedTab(WidgetTester tester) => tester.widget<AmansiNavBar>(find.byType(AmansiNavBar)).currentIndex;

  testWidgets('a restaurant waiting for an answer is told at once that it was accepted', (tester) async {
    app.account.account = accountThatIs(BusinessStatus.pendingReview);
    await app.open(tester);
    expect(find.byType(BusinessStatusScreen), findsOneWidget);
    expect(app.pushTokens.calls, [startsWith('register:token-1')]);

    app.account.account = accountThatIs(BusinessStatus.active);
    await arrive(tester, const PushTap(type: 'BUSINESS_APPROVED', title: 'Restaurant accepté'));

    expect(app.alerts.shown.single.title, 'Restaurant accepté');
    expect(find.byType(OrdersPage), findsOneWidget);
  });

  testWidgets('a refusal shows its reason without asking the restaurant to refresh', (tester) async {
    app.account.account = accountThatIs(BusinessStatus.pendingReview);
    await app.open(tester);

    app.account.account = const VendorAccount(
      staffId: 'awa',
      businessName: 'Chez Awa',
      status: BusinessStatus.rejected,
      rejectionReason: 'Photo illisible',
    );
    await tapAlert(tester, const PushTap(type: 'BUSINESS_REJECTED'));

    expect(find.text('Photo illisible'), findsOneWidget);
    expect(find.byType(NotificationsScreen), findsNothing);
  });

  testWidgets('touching a rider alert opens its order', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    await app.open(tester);

    await tapAlert(tester, const PushTap(type: 'ORDER_RIDER_AT_RESTAURANT', orderId: 'id-NEW1', notificationId: 'n-1'));

    expect(find.byType(OrderDetailsScreen), findsOneWidget);
    expect(app.notifications.calls, contains('markRead:n-1'));
  });

  testWidgets('touching a message alert opens the messages', (tester) async {
    await app.open(tester);

    await tapAlert(tester, const PushTap(type: 'CHAT_MESSAGE', conversationId: 'c-1'));

    expect(selectedTab(tester), 2);
  });

  testWidgets('touching a subscription alert opens the notifications', (tester) async {
    await app.open(tester);

    await tapAlert(tester, const PushTap(type: 'SUBSCRIPTION_DUE_SOON'));

    expect(find.byType(NotificationsScreen), findsOneWidget);
  });
}
