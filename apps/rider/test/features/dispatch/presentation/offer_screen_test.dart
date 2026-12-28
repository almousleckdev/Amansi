import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/core/time/clock_provider.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/dispatch/presentation/screens/offer_screen.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/fake_driver_map.dart';
import '../../../support/rider_test_app.dart';
import '../../../support/test_formats.dart';

void main() {
  late RiderTestApp app;

  setUp(() {
    app = RiderTestApp();
    app.repository.offer = OfferDto.fromJson(offerJson());
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openOffer(WidgetTester tester, {RiderTestApp? using}) async {
    final target = using ?? app;
    await target.pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const OfferScreen(offerId: 'offer-1'))),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await settle(tester);
    await settle(tester);
  }

  testWidgets('shows the time left, the route and every detail of the offer', (tester) async {
    await openOffer(tester);

    expect(find.text('00:48'), findsOneWidget);
    expect(find.text('Temps restant'), findsOneWidget);
    expect(find.text('Le Jardin – Restaurant'), findsOneWidget);
    expect(find.text('2,4 km • 12 min'), findsOneWidget);
    expect(find.text('Avenue de l\'Indépendance, Bamako'), findsOneWidget);
    expect(find.text('Client'), findsOneWidget);
    expect(find.text('Quartier Sebenikoro, Bamako'), findsOneWidget);
    expect(find.text('4,8 km • 18 min'), findsOneWidget);
    expect(find.text('Frais de livraison'), findsOneWidget);
    expect(find.text(frenchAmount(2000)), findsOneWidget);
    expect(find.text('Gain total estimé'), findsOneWidget);
    expect(find.text(frenchAmount(1850)), findsOneWidget);
    expect(find.text('Refuser'), findsOneWidget);
    expect(find.text('Accepter'), findsOneWidget);
  });

  testWidgets('draws the route between the restaurant and the customer', (tester) async {
    await openOffer(tester);

    final map = renderedMaps.last;
    expect(map.pins.length, 2);
    expect(map.route.length, 2);
    expect(map.route.first.latitude, 12.6392);
    expect(map.route.last.latitude, 12.67);
  });

  testWidgets('the countdown follows the clock and tells the driver when the offer expires', (tester) async {
    var now = testNow;
    final custom = RiderTestApp();
    custom.repository.offer = OfferDto.fromJson(offerJson());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...custom.overrides, clockProvider.overrideWithValue(() => now)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: const OfferScreen(offerId: 'offer-1'),
        ),
      ),
    );
    await tester.pump();
    await settle(tester);

    now = testNow.add(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:18'), findsOneWidget);
  });

  testWidgets('accepting opens the delivery in progress', (tester) async {
    await openOffer(tester);

    await tester.tap(find.text('Accepter'));
    await settle(tester);
    await settle(tester);

    expect(app.repository.calls, contains('acceptOffer:offer-1'));
    expect(find.text('Livraison en cours'), findsOneWidget);
    expect(find.text('Aller au restaurant'), findsOneWidget);
  });

  testWidgets('declining tells the server and goes back', (tester) async {
    await openOffer(tester);

    await tester.tap(find.text('Refuser'));
    await settle(tester);

    expect(app.repository.calls, contains('declineOffer:offer-1'));
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('closing goes back without answering', (tester) async {
    await openOffer(tester);

    await tester.tap(find.byTooltip('Fermer'));
    await settle(tester);

    expect(find.text('open'), findsOneWidget);
    expect(app.repository.calls.where((call) => call.startsWith('declineOffer')), isEmpty);
  });

  testWidgets('an offer someone else took says it is no longer available', (tester) async {
    await openOffer(tester);
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'OFFER_NO_LONGER_AVAILABLE');

    await tester.tap(find.text('Accepter'));
    await settle(tester);

    expect(find.text('Cette demande n\'est plus disponible.'), findsOneWidget);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('goes back when the offer disappears from the server', (tester) async {
    await openOffer(tester);

    app.repository.offer = null;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);

    expect(find.text('open'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OfferScreen), findsNothing);
  });

  testWidgets('on iOS the buttons are Cupertino', (tester) async {
    await openOffer(tester, using: RiderTestApp(platform: TargetPlatform.iOS)..repository.offer = app.repository.offer);

    expect(find.widgetWithText(CupertinoButton, 'Accepter'), findsOneWidget);
    expect(find.widgetWithText(AmansiButton, 'Refuser'), findsOneWidget);
  });
}
