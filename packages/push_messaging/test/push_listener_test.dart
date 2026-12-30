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

  Future<void> pumpListener(
    WidgetTester tester, {
    Locale locale = const Locale('fr'),
    bool enabled = true,
    AlertPresenter? presenter,
    bool Function(PushTap push)? shouldDisplay,
  }) {
    return tester.pumpWidget(
      Localizations(
        locale: locale,
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: PushListener(
          registration: PushRegistration(gateway: gateway, api: api, platformName: () => 'IOS'),
          onArrival: arrivals.add,
          onTap: taps.add,
          enabled: enabled,
          presenter: presenter,
          shouldDisplay: shouldDisplay,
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

  testWidgets('registers again in the new language when the language changes', (tester) async {
    await pumpListener(tester);
    await tester.pump();
    await pumpListener(tester, locale: const Locale('en'));
    await tester.pump();

    expect(api.calls, ['register:token-1:IOS:fr', 'register:token-1:IOS:en']);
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

  testWidgets('does nothing while it is disabled', (tester) async {
    await pumpListener(tester, enabled: false);
    await tester.pump();

    gateway.tapController.add(const PushTap(type: 'ORDER_READY'));
    await tester.pump();

    expect(api.calls, isEmpty);
    expect(taps, isEmpty);
  });

  testWidgets('registers the device when it becomes enabled and removes it when disabled again', (tester) async {
    await pumpListener(tester, enabled: false);
    await pumpListener(tester);
    await tester.pump();

    expect(api.calls, ['register:token-1:IOS:fr']);

    await pumpListener(tester, enabled: false);
    await tester.pump();
    gateway.tapController.add(const PushTap(type: 'ORDER_READY'));
    await tester.pump();

    expect(api.calls.last, startsWith('unregister'));
    expect(taps, isEmpty);
  });

  group('foreground alerts', () {
    testWidgets('shows a push that arrives while the app is open', (tester) async {
      final presenter = FakeAlertPresenter();
      await pumpListener(tester, presenter: presenter);

      gateway.arrivalController.add(const PushTap(type: 'ORDER_ACCEPTED', title: 'Order accepted', body: 'On its way'));
      await tester.pump();

      expect(presenter.shown.single.title, 'Order accepted');
      expect(arrivals.single.type, 'ORDER_ACCEPTED');
    });

    testWidgets('the app can decline to show an alert', (tester) async {
      final presenter = FakeAlertPresenter();
      await pumpListener(tester, presenter: presenter, shouldDisplay: (push) => push.type != 'CHAT_MESSAGE');

      gateway.arrivalController.add(const PushTap(type: 'CHAT_MESSAGE', title: 'New message'));
      await tester.pump();

      expect(presenter.shown, isEmpty);
      expect(arrivals, hasLength(1));
    });

    testWidgets('tapping an alert the app showed is handled like a tapped push', (tester) async {
      final presenter = FakeAlertPresenter();
      await pumpListener(tester, presenter: presenter);

      presenter.tapController.add(const PushTap(type: 'CHAT_MESSAGE', conversationId: 'c-1'));
      await tester.pump();

      expect(taps.single.conversationId, 'c-1');
    });

    testWidgets('shows nothing while the listener is disabled', (tester) async {
      final presenter = FakeAlertPresenter();
      await pumpListener(tester, presenter: presenter, enabled: false);

      gateway.arrivalController.add(const PushTap(type: 'ORDER_ACCEPTED', title: 'x'));
      await tester.pump();

      expect(presenter.shown, isEmpty);
    });
  });
}
