import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/data/table_watch.dart';
import 'package:user_app/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_tab.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/restaurant/presentation/providers/restaurant_menu_provider.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../profile/support/fakes.dart';
import '../../restaurant/support/fakes.dart';
import '../support/fake_table_watch_repository.dart';
import '../support/fakes.dart';

Finder _button(String label) => find.widgetWithText(AmansiButton, label);

void main() {
  late FakeBookingRepository bookings;
  late FakeTableWatchRepository watches;

  setUp(() {
    bookings = FakeBookingRepository();
    watches = FakeTableWatchRepository();
  });

  Future<void> open(WidgetTester tester, Widget screen, {Size size = const Size(400, 1800), double letters = 1}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = letters;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isSignedInProvider.overrideWithValue(true),
          bookingRepositoryProvider.overrideWithValue(bookings),
          tableWatchRepositoryProvider.overrideWithValue(watches),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 10, 10, 8)),
          restaurantMenuProvider.overrideWith((ref, locationId) async => buildMenu(location: buildLocation())),
          customerProfileRepositoryProvider.overrideWithValue(
            FakeCustomerProfileRepository(
              profile: const CustomerProfileDto(id: 'u1', phoneNumber: '+22370000001'),
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final form = Scaffold(
    body: SingleChildScrollView(
      child: BookingTab(
        locationId: 'loc-1',
        menu: buildMenu(location: buildLocation()),
      ),
    ),
  );

  TableWatch waiting({DateTime? openingAt}) => TableWatch(
    id: 'w-1',
    locationId: 'loc-1',
    businessName: 'Chez Fatou',
    day: DateTime(2026, 10, 10),
    partySize: 4,
    from: '19:00',
    until: '21:00',
    openingAt: openingAt,
  );

  testWidgets('a customer without a table asks to be told, for the hours that are full', (tester) async {
    await open(tester, form);
    await tester.tap(_button("M'avertir si une table se libère"));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucune table ne vous est gardée'), findsOneWidget);

    await tester.tap(_button("M'avertir"));
    await tester.pumpAndSettle();

    expect((watches.asked.single.from, watches.asked.single.until), ('20:00', '20:00'));
    expect(watches.asked.single.partySize, 2);
    expect(find.text('Vous serez averti si une table se libère.'), findsOneWidget);
  });

  testWidgets('the last hour never comes before the first', (tester) async {
    bookings.slots = [
      for (final hour in [18, 19, 20]) buildSlot(hour: hour, available: false),
    ];
    await open(tester, form);
    await tester.tap(_button("M'avertir si une table se libère"));
    await tester.pumpAndSettle();

    await tester.tap(find.text('À partir de'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '20:00'));
    await tester.pumpAndSettle();
    await tester.tap(_button("M'avertir"));
    await tester.pumpAndSettle();

    expect((watches.asked.single.from, watches.asked.single.until), ('20:00', '20:00'));
  });

  testWidgets('a refusal stays in the sheet and says why', (tester) async {
    watches.refusal = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'BOOKING_TOO_MANY_WATCHES');
    await open(tester, form);
    await tester.tap(_button("M'avertir si une table se libère"));
    await tester.pumpAndSettle();
    await tester.tap(_button("M'avertir"));
    await tester.pumpAndSettle();

    expect(find.textContaining('Vous attendez déjà 5 tables'), findsOneWidget);
  });

  testWidgets('with a table at every hour there is nothing to ask', (tester) async {
    bookings.slots = [buildSlot(hour: 19)];
    await open(tester, form);

    expect(_button("M'avertir si une table se libère"), findsNothing);
  });

  testWidgets('my requests are in my bookings and can be stopped', (tester) async {
    watches.watches = [waiting()];
    await open(tester, const MyBookingsScreen());
    expect(find.text('Entre 19:00 et 21:00'), findsOneWidget);

    await tester.tap(find.text('Ne plus être averti'));
    await tester.pumpAndSettle();

    expect(watches.stopped, ['w-1']);
    expect(find.text('Entre 19:00 et 21:00'), findsNothing);
  });

  testWidgets('a table that opened is booked in one step', (tester) async {
    watches.watches = [waiting(openingAt: DateTime.utc(2026, 10, 10, 20))];
    await open(tester, const MyBookingsScreen());

    await tester.tap(_button('Réserver à 20:00'));
    await tester.pumpAndSettle();
    await tester.tap(_button('Envoyer la demande'));
    await tester.pumpAndSettle();

    final sent = bookings.created.single.details;
    expect((sent.date, sent.time, sent.partySize), ('2026-10-10', '20:00', 4));
  });

  testWidgets('large letters fit on a small phone', (tester) async {
    watches.watches = [waiting(openingAt: DateTime.utc(2026, 10, 10, 20))];
    await open(tester, const MyBookingsScreen(), size: const Size(320, 568), letters: 2);

    expect(tester.takeException(), isNull);
  });
}
