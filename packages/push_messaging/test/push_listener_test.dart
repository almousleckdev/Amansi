import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakePushGateway gateway;
  late FakePushTokenApi api;
  late List<PushTap> arrivals;
  late List<PushTap> taps;

  setUp(() {
    gateway = FakePushGateway();
    api = FakePushTokenApi();
    arrivals = [];
    taps = [];
  });

  Future<void> pumpListener(WidgetTester tester, {Locale locale = const Locale('fr')}) {
    return tester.pumpWidget(
      Localizations(
        locale: locale,
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: PushListener(
          registration: PushRegistration(gateway: gateway, api: api, platformName: () => 'IOS'),
          onArrival: arrivals.add,
          onTap: taps.add,
          child: const SizedBox(),
        ),
      ),
    );
  }

  testWidgets('registers the device in the language the app is showing', (tester) async {
    await pumpListener(tester, locale: const Locale('en'));
    await tester.pump();

    expect(api.calls, ['register:token-1:IOS:en']);
  });

  testWidgets('hands over a push that arrives while the app is open', (tester) async {
    await pumpListener(tester);

    gateway.arrivalController.add(const PushTap(type: 'ORDER_ACCEPTED', notificationId: 'n-1'));
    await tester.pump();

    expect(arrivals.single.type, 'ORDER_ACCEPTED');
    expect(taps, isEmpty);
  });

  testWidgets('hands over a push the user tapped', (tester) async {
    await pumpListener(tester);

    gateway.tapController.add(const PushTap(type: 'NEW_DELIVERY_OFFER'));
    await tester.pump();

    expect(taps.single.type, 'NEW_DELIVERY_OFFER');
    expect(arrivals, isEmpty);
  });

  testWidgets('stops listening when it leaves the screen', (tester) async {
    await pumpListener(tester);
    await tester.pumpWidget(const SizedBox());

    gateway.tapController.add(const PushTap(type: 'ORDER_READY'));
    gateway.arrivalController.add(const PushTap(type: 'ORDER_READY'));
    await tester.pump();

    expect(taps, isEmpty);
    expect(arrivals, isEmpty);
  });
}
