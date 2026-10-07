import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/features/home/data/day_hours_dto.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/opening_hours_card.dart';
import 'package:user_app/features/restaurant/presentation/widgets/restaurant_info_tab.dart';
import 'package:user_app/features/restaurant/presentation/widgets/restaurant_map_card.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../../core/platform/support/fake_external_actions.dart';
import '../support/fakes.dart';

const _mapKey = Key('fake-map');
final _wednesdayNoon = DateTime.utc(2026, 10, 7, 12);

Widget _fakeMap(double latitude, double longitude) => SizedBox(key: _mapKey, child: Text('$latitude,$longitude'));

Future<AppLocalizations> _pump(
  WidgetTester tester,
  StorefrontLocationDto location, {
  FakeExternalActions? actions,
  TargetPlatform platform = TargetPlatform.android,
}) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [externalActionsProvider.overrideWithValue(actions ?? FakeExternalActions())],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RestaurantInfoTab(location: location, mapBuilder: _fakeMap, now: _wednesdayNoon),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(RestaurantInfoTab)));
}

void main() {
  testWidgets('shows the address, the phone number and whether the restaurant is open', (tester) async {
    final l10n = await _pump(tester, buildLocation());

    expect(find.text(l10n.infoAddressLabel), findsOneWidget);
    expect(find.text('ACI 2000, Bamako'), findsOneWidget);
    expect(find.text(l10n.infoPhoneLabel), findsOneWidget);
    expect(find.text('70000000'), findsOneWidget);
    expect(find.textContaining('+223'), findsNothing);
    expect(find.text(l10n.infoStatusLabel), findsOneWidget);
    expect(find.text(l10n.openStatusLabel), findsOneWidget);
  });

  testWidgets('shows the distance only when it is known', (tester) async {
    final l10n = await _pump(tester, buildLocation(distanceMeters: 1200));
    expect(find.text('1.2 km'), findsOneWidget);

    await _pump(tester, buildLocation());
    expect(find.text(l10n.infoDistanceLabel), findsNothing);
  });

  testWidgets('says table booking is available only for restaurants that take bookings', (tester) async {
    final l10n = await _pump(tester, buildLocation());
    expect(find.text(l10n.infoBookingsLabel), findsOneWidget);

    await _pump(tester, buildLocation(acceptsBookings: false));
    expect(find.text(l10n.infoBookingsLabel), findsNothing);
  });

  testWidgets('tapping the phone number calls the restaurant', (tester) async {
    final actions = FakeExternalActions();
    await _pump(tester, buildLocation(), actions: actions);

    await tester.tap(find.text('70000000'));
    await tester.pump();

    expect(actions.calls, ['+22370000000']);
  });

  testWidgets('tapping the address opens directions to the restaurant coordinates', (tester) async {
    final actions = FakeExternalActions();
    await _pump(tester, buildLocation(), actions: actions);

    await tester.tap(find.text('ACI 2000, Bamako'));
    await tester.pump();

    expect(actions.directions, hasLength(1));
    expect(actions.directions.single.latitude, 12.6392);
    expect(actions.directions.single.longitude, -8.0029);
  });

  testWidgets('shows a map of the restaurant at the bottom with an icon that opens directions', (tester) async {
    final actions = FakeExternalActions();
    final l10n = await _pump(tester, buildLocation(), actions: actions);

    expect(find.byKey(_mapKey), findsOneWidget);
    expect(find.text('12.6392,-8.0029'), findsOneWidget);
    expect(find.text(l10n.infoLocationTitle), findsOneWidget);
    final map = tester.getTopLeft(find.byKey(_mapKey)).dy;
    final hours = tester.getTopLeft(find.byType(OpeningHoursCard)).dy;
    expect(map, greaterThan(hours));

    await tester.tap(find.descendant(of: find.byType(RestaurantMapCard), matching: find.byType(IconButton)));
    await tester.pump();

    expect(actions.directions, hasLength(1));
  });

  testWidgets('tapping the map itself opens directions too', (tester) async {
    final actions = FakeExternalActions();
    await _pump(tester, buildLocation(), actions: actions);

    await tester.tap(find.byKey(_mapKey));
    await tester.pump();

    expect(actions.directions, hasLength(1));
  });

  testWidgets('tells the customer when the phone or the maps app cannot be opened', (tester) async {
    final actions = FakeExternalActions(canOpen: false);
    final l10n = await _pump(tester, buildLocation(), actions: actions);

    await tester.tap(find.text('70000000'));
    await tester.pump();

    expect(find.text(l10n.couldNotOpenMessage), findsOneWidget);
  });

  testWidgets('lists the weekly opening hours with today highlighted', (tester) async {
    final l10n = await _pump(tester, buildLocation());

    expect(find.text(l10n.infoOpeningHoursTitle), findsOneWidget);
    expect(find.text('08:00 – 22:00'), findsNWidgets(7));
    expect(find.text('Monday'), findsOneWidget);
    expect(find.text('Sunday'), findsOneWidget);
    expect(find.text(l10n.infoTodayLabel), findsOneWidget);
    final today = find.ancestor(of: find.text(l10n.infoTodayLabel), matching: find.byType(Row)).first;
    expect(find.descendant(of: today, matching: find.text('Wednesday')), findsOneWidget);
  });

  testWidgets('shows a day without opening hours as closed', (tester) async {
    final location = buildLocation(
      openingHours: [DayHoursDto(weekday: DateTime.monday, opensAt: '09:00', closesAt: '18:00')],
    );
    final l10n = await _pump(tester, location);

    expect(find.text('09:00 – 18:00'), findsOneWidget);
    expect(find.text(l10n.infoClosedDayLabel), findsNWidgets(6));
  });

  testWidgets('hides the opening hours card when the hours are unknown', (tester) async {
    await _pump(tester, buildLocation(openingHours: const []));

    expect(find.byType(OpeningHoursCard), findsNothing);
  });

  testWidgets('uses Material icons on Android', (tester) async {
    await _pump(tester, buildLocation());

    expect(find.byIcon(Icons.phone_outlined), findsWidgets);
    expect(find.byIcon(Icons.directions_outlined), findsWidgets);
    expect(find.byIcon(CupertinoIcons.phone), findsNothing);
    expect(find.byType(CupertinoButton), findsNothing);
  });

  testWidgets('uses Cupertino icons and buttons on iOS', (tester) async {
    await _pump(tester, buildLocation(), platform: TargetPlatform.iOS);

    expect(find.byIcon(CupertinoIcons.phone), findsWidgets);
    expect(find.byIcon(CupertinoIcons.location_north), findsWidgets);
    expect(find.byIcon(Icons.phone_outlined), findsNothing);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('the map card shows the directions icon in the Amansi primary color', (tester) async {
    await _pump(tester, buildLocation());

    final circle = tester.widget<DecoratedBox>(
      find.descendant(of: find.byType(RestaurantMapCard), matching: find.byType(DecoratedBox)).first,
    );
    expect((circle.decoration as BoxDecoration).color, AmansiColors.primary);
  });
}
