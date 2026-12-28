import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/app/rider_shell.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/dispatch_actions.dart';

import '../support/dispatch_json.dart';
import '../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openWithAnOffer(WidgetTester tester, {Map<String, Object> preferences = const {}}) async {
    app.repository.offer = OfferDto.fromJson(offerJson());
    await app.pump(tester, const RiderShell(), preferences: preferences);
    await settle(tester);
  }

  testWidgets('an offer rings even when no push arrived', (tester) async {
    await openWithAnOffer(tester);

    final ring = app.alerts.shown.single;
    expect(ring.type, 'NEW_DELIVERY_OFFER');
    expect(ring.title, 'Nouvelle livraison');
    expect(ring.rings, isTrue);
  });

  testWidgets('the ring is raised again and again until the rider answers', (tester) async {
    await openWithAnOffer(tester);

    await tester.pump(const Duration(seconds: 19));

    expect(app.alerts.shown.length, 3);
    expect(app.alerts.stops, 0);
  });

  testWidgets('coming back to the app raises the ring again', (tester) async {
    await openWithAnOffer(tester);

    app.resumes.add(null);
    await settle(tester);

    expect(app.alerts.shown.length, 2);
  });

  testWidgets('an answered offer never rings again', (tester) async {
    await openWithAnOffer(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));

    await container.read(dispatchActionsProvider).declineOffer('offer-1');
    app.resumes.add(null);
    await tester.pump(const Duration(seconds: 20));

    expect(app.alerts.stops, greaterThan(0));
    expect(app.alerts.shown.length, 1);
  });

  testWidgets('the ring ends with the offer even when the network is gone', (tester) async {
    await openWithAnOffer(tester);

    app.now = testNow.add(const Duration(seconds: 49));
    await tester.pump(const Duration(seconds: 30));

    expect(app.alerts.shown.length, 1);
    expect(app.alerts.stops, 1);
  });

  testWidgets('an answer that never reached the server lets the offer ring again', (tester) async {
    await openWithAnOffer(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.network);

    await expectLater(container.read(dispatchActionsProvider).acceptOffer('offer-1'), throwsA(isA<ApiException>()));
    await tester.pump(const Duration(seconds: 10));

    expect(app.alerts.shown.length, greaterThan(1));
  });

  testWidgets('the push for an offer already ringing in the app does not ring a second time', (tester) async {
    await openWithAnOffer(tester);

    app.pushGateway.arrivalController.add(
      const PushTap(type: 'NEW_DELIVERY_OFFER', title: 'Nouvelle livraison', ringFor: Duration(seconds: 28)),
    );
    await settle(tester);

    expect(app.alerts.shown.length, 1);
  });

  testWidgets('nothing rings when the rider turned notifications off', (tester) async {
    await openWithAnOffer(tester, preferences: {'amansi.driver.push.enabled': false});

    await tester.pump(const Duration(seconds: 10));

    expect(app.alerts.shown, isEmpty);
  });
}
