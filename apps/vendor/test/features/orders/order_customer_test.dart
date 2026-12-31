import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/orders/data/order_customer.dart';
import 'package:vendor_app/features/orders/data/order_recipient.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';

import '../../support/test_orders.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  const aminata = OrderCustomer(name: 'Aminata Diallo');
  const recipient = OrderRecipient(
    name: 'Aminata Diallo',
    phone: '+22370000001',
    label: 'Maison',
    address: 'Rue 14, Près du pont',
  );

  setUp(() => app = VendorTestApp(signedIn: true));

  Finder contact(AmansiIconData icon) =>
      find.byWidgetPredicate((widget) => widget is AmansiContactButton && widget.icon == icon);

  Future<void> openDetails(WidgetTester tester, String code) async {
    await app.open(tester);
    await tester.tap(find.text(code));
    await tester.pumpAndSettle();
  }

  testWidgets('a ticket names the customer', (tester) async {
    app.orders.orders = [testOrder('9XHB', customer: aminata)];
    await app.open(tester);

    expect(find.text('Aminata Diallo'), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('the details show who ordered and where it goes, and call them', (tester) async {
    app.orders.orders = [testOrder('9XHB', customer: aminata, recipient: recipient)];
    await openDetails(tester, '9XHB');

    expect(find.text('Aminata Diallo'), findsOneWidget);
    expect(find.text('Maison'), findsOneWidget);
    expect(find.text('Rue 14, Près du pont'), findsOneWidget);
    expect(find.textContaining('Pour '), findsNothing);

    await tester.tap(contact(AmansiIcons.phone));
    await tester.pumpAndSettle();
    expect(app.openedLinks, [Uri.parse('tel:+22370000001')]);
  }, variant: bothPlatforms);

  testWidgets('an order for someone else says for whom', (tester) async {
    app.orders.orders = [
      testOrder(
        '9XHB',
        customer: aminata,
        recipient: const OrderRecipient(name: 'Moussa Keïta', address: 'Près du pont'),
      ),
    ];
    await openDetails(tester, '9XHB');

    expect(find.text('Pour Moussa Keïta'), findsOneWidget);
    expect(contact(AmansiIcons.phone), findsNothing);
  });

  testWidgets('once the order is closed the customer can no longer be reached', (tester) async {
    app.orders.orders = [testOrder('T6QA', status: OrderStatus.delivered, customer: aminata, recipient: recipient)];
    await app.open(tester);
    await tester.tap(find.text('Prêtes 0'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('T6QA'));
    await tester.pumpAndSettle();

    expect(find.text('Aminata Diallo'), findsOneWidget);
    expect(contact(AmansiIcons.phone), findsNothing);
    expect(contact(AmansiIcons.chat), findsNothing);
  });

  testWidgets('a deleted account leaves no name behind', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await openDetails(tester, '9XHB');

    expect(find.text('Client'), findsOneWidget);
  });

  testWidgets('the customer of a ready order can be written to without opening it', (tester) async {
    app.orders.orders = [testOrder('H8YE', status: OrderStatus.readyForPickup, customer: aminata)];
    await app.open(tester);
    await tester.tap(find.text('Prêtes 1'));
    await tester.pumpAndSettle();
    await tester.tap(contact(AmansiIcons.chat));
    await tester.pumpAndSettle();

    expect(app.chat.calls, contains('open:id-H8YE:CUSTOMER'));
  }, variant: bothPlatforms);
}
