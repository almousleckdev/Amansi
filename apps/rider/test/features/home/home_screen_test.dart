import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:rider_app/features/home/presentation/widgets/today_stats.dart';
import 'package:rider_app/features/home/presentation/widgets/today_stats_skeleton.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/widgets/refresh_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/app/rider_tab.dart';
import 'package:rider_app/app/rider_tab_provider.dart';
import 'package:rider_app/features/dispatch/data/day_summary_dto.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/location_problem.dart';
import 'package:rider_app/features/dispatch/presentation/providers/location_problem_provider.dart';
import 'package:rider_app/features/home/presentation/screens/home_screen.dart';

import '../../support/dispatch_json.dart';
import '../../support/fake_driver_map.dart';
import '../../support/rider_test_app.dart';
import '../../support/test_formats.dart';

Finder _bell(AmansiIconData icon) =>
    find.byWidgetPredicate((widget) => widget is AmansiNotificationBell && widget.icon == icon);

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  void goOffline() {
    app.repository.presenceState = PresenceDto.fromJson(
      presenceJson(availability: 'OFFLINE', reachable: false, withPosition: false),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the chat button opens the messages with Naddina Support first', (tester) async {
    app.chatApi.list = [chatConversation(id: 'support', isSupport: true)];
    await app.pump(tester, const HomeScreen());
    await settle(tester);

    await tester.tap(_bell(AmansiIcons.chat));
    await settle(tester);
    await settle(tester);

    expect(find.byType(ChatListScreen), findsOneWidget);
    expect(find.text('Naddina Support'), findsOneWidget);
  });

  testWidgets('the chat button shows how many messages are unread', (tester) async {
    app.chatApi.unread = 5;
    await app.pump(tester, const HomeScreen());
    await settle(tester);

    expect(find.descendant(of: find.byKey(HomeScreen.chatBadgeKey), matching: find.text('5')), findsOneWidget);
  });

  testWidgets('the chat button shows no badge when nothing is unread', (tester) async {
    await app.pump(tester, const HomeScreen());
    await settle(tester);

    expect(find.byKey(HomeScreen.chatBadgeKey), findsNothing);
  });

  testWidgets('the refresh button reloads the presence, the offer and the delivery', (tester) async {
    await app.pump(tester, const HomeScreen());
    await settle(tester);
    final before = app.repository.calls.where((call) => call == 'presence').length;

    await tester.tap(find.byType(RefreshButton));
    await settle(tester);

    expect(app.repository.calls.where((call) => call == 'presence').length, before + 1);
    expect(app.repository.calls, contains('currentDelivery'));
  });

  group('offline', () {
    setUp(goOffline);

    testWidgets('shows only the offline pill', (tester) async {
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.text('Hors ligne'), findsOneWidget);
      expect(find.text('Vous êtes hors ligne'), findsNothing);
      expect(find.text('Nouvelle offre de livraison'), findsNothing);
    });

    testWidgets('while offline with no offer, the map centers on the device GPS position, not the hardcoded default', (
      tester,
    ) async {
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(renderedMaps.last.centerLatitude, app.location.position.latitude);
      expect(renderedMaps.last.centerLongitude, app.location.position.longitude);
    });

    testWidgets('while offline with no offer and no GPS fix, the map falls back to the hardcoded default', (
      tester,
    ) async {
      app.location.serviceEnabled = false;
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(renderedMaps.last.centerLatitude, 12.6392);
      expect(renderedMaps.last.centerLongitude, -8.0029);
    });

    testWidgets('going online sends the device position and shows the online state', (tester) async {
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(app.repository.calls, contains('goOnline:12.64,-8.0'));
      expect(find.text('En ligne'), findsOneWidget);
      expect(find.text('Aucune demande pour le moment'), findsNothing);
    });

    testWidgets('the first time online a dialog explains that the position is shared during deliveries', (
      tester,
    ) async {
      await app.pump(tester, const HomeScreen(), preferences: {'amansi.driver.location_disclosure_accepted': false});
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(find.text('Partager votre position'), findsOneWidget);
      expect(find.textContaining('même quand l\'application est fermée'), findsOneWidget);
      expect(app.repository.calls.where((call) => call.startsWith('goOnline')), isEmpty);

      await tester.tap(find.text('J\'ai compris'));
      await settle(tester);

      expect(app.repository.calls, contains('goOnline:12.64,-8.0'));
      expect(find.text('En ligne'), findsOneWidget);
    });

    testWidgets('refusing the explanation keeps the driver offline and asks nothing from the phone', (tester) async {
      await app.pump(tester, const HomeScreen(), preferences: {'amansi.driver.location_disclosure_accepted': false});
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);
      await tester.tap(find.text('Annuler'));
      await settle(tester);

      expect(app.repository.calls.where((call) => call.startsWith('goOnline')), isEmpty);
      expect(app.location.requests, 0);
      expect(find.text('Hors ligne'), findsOneWidget);
    });

    testWidgets('the explanation is shown only once', (tester) async {
      await app.pump(tester, const HomeScreen(), preferences: {'amansi.driver.location_disclosure_accepted': false});
      await settle(tester);
      await tester.tap(find.text('Hors ligne'));
      await settle(tester);
      await tester.tap(find.text('J\'ai compris'));
      await settle(tester);
      await tester.tap(find.text('En ligne'));
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(find.text('Partager votre position'), findsNothing);
      expect(find.text('En ligne'), findsOneWidget);
    });

    testWidgets('the first time online on Android the rider is shown how to keep the app running', (tester) async {
      await app.pump(tester, const HomeScreen(), preferences: {'amansi.driver.battery_advice_shown': false});
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(app.repository.calls, contains('goOnline:12.64,-8.0'));
      expect(find.text('Restez joignable'), findsOneWidget);

      await tester.tap(find.text('Ouvrir les réglages'));
      await settle(tester);

      expect(app.external.openedAppSettings, 1);
      expect(find.text('Restez joignable'), findsNothing);
    });

    testWidgets('the battery advice is shown only once, even when it was put off', (tester) async {
      await app.pump(tester, const HomeScreen(), preferences: {'amansi.driver.battery_advice_shown': false});
      await settle(tester);
      await tester.tap(find.text('Hors ligne'));
      await settle(tester);
      await tester.tap(find.text('Plus tard'));
      await settle(tester);
      await tester.tap(find.text('En ligne'));
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(find.text('Restez joignable'), findsNothing);
      expect(app.external.openedAppSettings, 0);
    });

    testWidgets('a simulated location is explained on the home screen', (tester) async {
      await app.pump(
        tester,
        const HomeScreen(),
        extraOverrides: [locationProblemProvider.overrideWith((ref) => LocationProblem.mockedLocation)],
      );
      await settle(tester);

      expect(find.textContaining('position simulée'), findsOneWidget);
    });

    testWidgets('a wrong phone clock is explained on the home screen', (tester) async {
      await app.pump(
        tester,
        const HomeScreen(),
        extraOverrides: [locationProblemProvider.overrideWith((ref) => LocationProblem.wrongPhoneClock)],
      );
      await settle(tester);

      expect(find.textContaining('date et l\'heure'), findsOneWidget);
    });

    testWidgets('no location warning is shown when there is no problem', (tester) async {
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.textContaining('position simulée'), findsNothing);
      expect(find.textContaining('date et l\'heure'), findsNothing);
    });

    testWidgets('a refused permission keeps the driver offline and explains why', (tester) async {
      app.location
        ..permission = LocationPermissionStatus.denied
        ..permissionAfterRequest = LocationPermissionStatus.denied;
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(find.text('Autorisez la localisation pour passer en ligne.'), findsOneWidget);
      expect(find.text('Hors ligne'), findsOneWidget);
    });

    testWidgets('a permission blocked in the settings offers to open them', (tester) async {
      app.location
        ..permission = LocationPermissionStatus.deniedForever
        ..permissionAfterRequest = LocationPermissionStatus.deniedForever;
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);
      expect(find.text('La localisation est désactivée pour Naddina. Activez-la dans les réglages.'), findsOneWidget);
      await tester.tap(find.text('Réglages'));
      await settle(tester);

      expect(app.location.settingsOpened, 1);
    });

    testWidgets('a phone with the location switched off cannot go online', (tester) async {
      app.location.serviceEnabled = false;
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(find.text('Activez la localisation de votre téléphone pour passer en ligne.'), findsOneWidget);
      expect(app.repository.calls.where((call) => call.startsWith('goOnline')), isEmpty);
    });

    testWidgets('a server refusal is shown in French', (tester) async {
      await app.pump(tester, const HomeScreen());
      await settle(tester);
      app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'DRIVER_NOT_APPROVED');

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(find.text('Votre compte n\'est pas encore approuvé.'), findsOneWidget);
    });
  });

  group('online', () {
    testWidgets('without an offer it shows only the online pill', (tester) async {
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.text('En ligne'), findsOneWidget);
      expect(find.text('Aucune demande pour le moment'), findsNothing);
      expect(find.byKey(const Key('fake_driver_map')), findsOneWidget);
    });

    testWidgets('going offline from the pill', (tester) async {
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      await tester.tap(find.text('En ligne'));
      await settle(tester);

      expect(app.repository.calls, contains('goOffline'));
      expect(find.text('Hors ligne'), findsOneWidget);
    });

    testWidgets('shows the offer card with the restaurant, the distance and the earning', (tester) async {
      app.repository.offer = OfferDto.fromJson(offerJson());
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.text('Nouvelle offre de livraison'), findsOneWidget);
      expect(find.text('Le Jardin – Restaurant'), findsOneWidget);
      expect(find.text('2,4 km • 12 min'), findsOneWidget);
      expect(find.text('Avenue de l\'Indépendance, Bamako'), findsOneWidget);
      expect(find.text('Quartier Sebenikoro, Bamako'), findsOneWidget);
      expect(find.text('Gain estimé'), findsOneWidget);
      expect(find.text(frenchAmount(1850)), findsOneWidget);
      expect(find.text('Accepter'), findsOneWidget);
      expect(find.text('Refuser'), findsOneWidget);
    });

    testWidgets('the map shows the restaurant pin of the offer', (tester) async {
      app.repository.offer = OfferDto.fromJson(offerJson());
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(renderedMaps.last.pins.single.latitude, 12.6392);
    });

    testWidgets('declining the offer tells the server and clears the card', (tester) async {
      app.repository.offer = OfferDto.fromJson(offerJson());
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      await tester.tap(find.text('Refuser'));
      await settle(tester);

      expect(app.repository.calls, contains('declineOffer:offer-1'));
      expect(find.text('Nouvelle offre de livraison'), findsNothing);
    });

    testWidgets('accepting the offer opens the delivery in progress', (tester) async {
      app.repository.offer = OfferDto.fromJson(offerJson());
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      await tester.tap(find.text('Accepter'));
      await settle(tester);
      await settle(tester);

      expect(app.repository.calls, contains('acceptOffer:offer-1'));
      expect(find.text('Livraison en cours'), findsOneWidget);
      expect(find.text('#AMS-4587ABCD'), findsOneWidget);
    });

    testWidgets('a delivery in progress takes the place of the offers', (tester) async {
      app.repository.delivery = DeliveryDto.fromJson(deliveryJson());
      app.repository.presenceState = PresenceDto.fromJson(presenceJson(availability: 'ON_DELIVERY'));
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.text('Livraison en cours'), findsOneWidget);
      expect(find.text('Voir'), findsOneWidget);
      expect(find.text('Nouvelle offre de livraison'), findsNothing);
    });
  });

  group('today', () {
    testWidgets('shows the deliveries, the earnings and the time online from the server', (tester) async {
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.text('Aujourd\'hui'), findsOneWidget);
      expect(find.text('Livraisons'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Gains'), findsOneWidget);
      expect(find.text(frenchAmount(7500)), findsOneWidget);
      expect(find.text('Heures en ligne'), findsOneWidget);
      expect(find.text('2h 45'), findsOneWidget);
    });

    testWidgets('pads the minutes', (tester) async {
      app.repository.summary = DaySummaryDto.fromJson(daySummaryJson(onlineSeconds: 3900));
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.text('1h 05'), findsOneWidget);
    });
  });

  testWidgets('the stats stay at the bottom of the screen, below the status pill', (tester) async {
    await app.pump(tester, const HomeScreen());
    await settle(tester);

    final screenHeight = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final pillBottom = tester.getBottomLeft(find.text('En ligne')).dy;
    final statsTop = tester.getTopLeft(find.text('Aujourd\'hui')).dy;

    expect(statsTop, greaterThan(pillBottom + 100));
    expect(tester.getBottomLeft(find.text('Heures en ligne')).dy, greaterThan(screenHeight * 0.8));
  });

  testWidgets('the bell shows how many notifications are unread and opens them', (tester) async {
    await app.pump(tester, const HomeScreen());
    await settle(tester);
    expect(find.byKey(AmansiNotificationBell.defaultBadgeKey), findsNothing);

    final unread = RiderTestApp();
    unread.notifications.unread = 2;
    await unread.pump(tester, const HomeScreen());
    await settle(tester);
    expect(
      find.descendant(of: find.byKey(AmansiNotificationBell.defaultBadgeKey), matching: find.text('2')),
      findsOneWidget,
    );

    await tester.tap(_bell(AmansiIcons.notifications));
    await settle(tester);
    await settle(tester);

    expect(find.text('Vous êtes à jour.'), findsOneWidget);
    expect(unread.notifications.calls, contains('markAllRead'));
  });

  testWidgets('the driver photo sits at the top left without a name and opens the profile tab', (tester) async {
    await app.pump(tester, const HomeScreen());
    await settle(tester);

    expect(find.text('Moussa Diarra'), findsNothing);
    expect(find.text('Naddina'), findsNothing);
    expect(find.text('Livraison • Rapide • Fiable'), findsNothing);
    final container = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
    expect(container.read(riderTabProvider), RiderTab.home);

    await tester.tap(find.byType(AmansiAvatar));
    await settle(tester);

    expect(container.read(riderTabProvider), RiderTab.profile);
  });

  testWidgets('the map starts at the very top of the screen', (tester) async {
    await app.pump(tester, const HomeScreen());
    await settle(tester);

    expect(tester.getTopLeft(find.byKey(const Key('fake_driver_map'))).dy, 0);
  });

  testWidgets('English is available', (tester) async {
    final english = RiderTestApp(locale: const Locale('en'));
    goOffline();
    english.repository.presenceState = app.repository.presenceState;
    await english.pump(tester, const HomeScreen());
    await settle(tester);

    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });

  group('on iOS', () {
    late RiderTestApp ios;

    setUp(() => ios = RiderTestApp(platform: TargetPlatform.iOS));

    testWidgets('the battery advice is not shown on iOS', (tester) async {
      ios.repository.presenceState = PresenceDto.fromJson(presenceJson(availability: 'OFFLINE'));
      await ios.pump(tester, const HomeScreen(), preferences: {'amansi.driver.battery_advice_shown': false});
      await settle(tester);

      await tester.tap(find.text('Hors ligne'));
      await settle(tester);

      expect(ios.repository.calls, contains('goOnline:12.64,-8.0'));
      expect(find.text('Restez joignable'), findsNothing);
    });

    testWidgets('uses Cupertino buttons and no Material ones', (tester) async {
      ios.repository.offer = OfferDto.fromJson(offerJson());
      await ios.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.byType(CupertinoButton), findsWidgets);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('accepting works the same', (tester) async {
      ios.repository.offer = OfferDto.fromJson(offerJson());
      await ios.pump(tester, const HomeScreen());
      await settle(tester);

      await tester.tap(find.text('Accepter'));
      await settle(tester);
      await settle(tester);

      expect(find.text('Livraison en cours'), findsOneWidget);
    });
  });

  group('on Android', () {
    testWidgets('uses Material buttons', (tester) async {
      app.repository.offer = OfferDto.fromJson(offerJson());
      await app.pump(tester, const HomeScreen());
      await settle(tester);

      expect(find.byType(CupertinoButton), findsNothing);
      expect(find.byType(ElevatedButton), findsWidgets);
    });
  });

  testWidgets('says the day could not be loaded and lets the rider try again', (tester) async {
    app.repository.summaryError = const ApiException(kind: ApiErrorKind.network);
    await app.pump(tester, const HomeScreen());
    await settle(tester);

    expect(find.byType(TodayStatsSkeleton), findsNothing);
    app.repository.summaryError = null;
    await tester.tap(find.text('Réessayer'));
    await settle(tester);

    expect(find.byType(TodayStats), findsOneWidget);
  });
}
