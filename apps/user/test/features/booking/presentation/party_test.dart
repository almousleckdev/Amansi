import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/application/booking_draft.dart';
import 'package:user_app/features/booking/application/party_draft.dart';
import 'package:user_app/features/booking/presentation/screens/booking_form_screen.dart';
import 'package:user_app/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:user_app/features/booking/presentation/screens/party_form_screen.dart';
import 'package:user_app/features/booking/presentation/screens/party_screen.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_tab.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/restaurant/presentation/providers/restaurant_menu_provider.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fake_table_watch_repository.dart';
import '../../profile/support/fakes.dart';
import '../../restaurant/support/fakes.dart';
import '../support/build_party.dart';
import '../support/fake_party_repository.dart';
import '../support/fakes.dart';

Finder _button(String label) => find.widgetWithText(AmansiButton, label);

void main() {
  late FakeBookingRepository bookings;
  late FakePartyRepository parties;

  setUp(() {
    bookings = FakeBookingRepository();
    parties = FakePartyRepository();
  });

  Future<void> open(WidgetTester tester, Widget screen, {Size size = const Size(400, 2400), double letters = 1}) async {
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
          partyRepositoryProvider.overrideWithValue(parties),
          tableWatchRepositoryProvider.overrideWithValue(FakeTableWatchRepository()),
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

  final tab = Scaffold(
    body: SingleChildScrollView(
      child: BookingTab(
        locationId: 'loc-1',
        menu: buildMenu(location: buildLocation()),
      ),
    ),
  );

  Widget form(BookingDraft draft, {BookingDto? existing}) => BookingFormScreen(
    locationId: 'loc-1',
    menu: buildMenu(location: buildLocation()),
    draft: draft,
    existing: existing,
  );

  BookingDraft ready({int day = 13}) => BookingDraft(contactPhone: '70000001')
    ..date = DateTime.utc(2026, 10, day)
    ..slot = SlotDto(startsAt: DateTime.utc(2026, 10, day, 19), available: true, remainingSeats: 4);

  testWidgets('a group too large for a table asks the restaurant for a party', (tester) async {
    await open(tester, tab);
    await tester.tap(find.text('Plus de 12 personnes ? Demandez une fête'));
    await tester.pumpAndSettle();

    expect(find.text('13'), findsOneWidget);
    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.tap(find.text('Heure'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20:00').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gâteau'));
    await tester.enterText(find.byType(EditableText).first, 'Place pour danser');
    await tester.pumpAndSettle();
    await tester.tap(_button('Envoyer la demande'));
    await tester.pumpAndSettle();

    expect(parties.asked.single.toJson(), {
      'locationId': 'loc-1',
      'date': '2026-10-10',
      'time': '20:00',
      'partySize': 14,
      'occasion': 'BIRTHDAY',
      'message': 'Place pour danser',
      'contactPhone': '+22370000001',
      'extras': ['cake'],
    });
    expect(find.textContaining('Demande envoyée'), findsOneWidget);
  });

  testWidgets('the extras ticked are sent with the booking', (tester) async {
    await open(tester, form(ready()));
    expect(find.text('Offert'), findsOneWidget);

    await tester.tap(find.text('Gâteau'));
    await tester.tap(find.text('Chanson'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chanson'));
    await tester.pumpAndSettle();
    await tester.tap(_button('Envoyer la demande'));
    await tester.pumpAndSettle();

    expect(bookings.created.single.toJson()['extras'], ['cake']);
  });

  testWidgets('an extra to ask for earlier cannot be ticked', (tester) async {
    await open(tester, form(ready(day: 11)));

    expect(find.text('2 jours avant'), findsOneWidget);
    await tester.tap(find.text('Gâteau'));
    await tester.pumpAndSettle();
    await tester.tap(_button('Envoyer la demande'));
    await tester.pumpAndSettle();

    expect(bookings.created.single.toJson()['extras'], isEmpty);
  });

  testWidgets('a proposal is read and accepted', (tester) async {
    parties.parties = [buildParty(status: PartyStatus.proposed)];
    await open(tester, const MyBookingsScreen());
    await tester.tap(find.text('Chez Fatou'));
    await tester.pumpAndSettle();

    for (final text in ['À confirmer', 'Tout le restaurant', 'Riz au gras et boissons']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tester.tap(_button('Accepter la proposition'));
    await tester.pumpAndSettle();

    expect(parties.accepted, ['o-1']);
    expect(_button('Voir ma réservation'), findsOneWidget);
    expect(_button('Accepter la proposition'), findsNothing);
  });

  testWidgets('a proposal changed meanwhile is explained', (tester) async {
    parties
      ..parties = [buildParty(status: PartyStatus.proposed)]
      ..refusal = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'PARTY_PROPOSAL_CHANGED');
    await open(tester, const PartyScreen(partyId: 'p-1'));
    await tester.tap(_button('Accepter la proposition'));
    await tester.pumpAndSettle();

    expect(find.textContaining('a changé sa proposition'), findsOneWidget);
  });

  testWidgets('refusing asks for a confirmation', (tester) async {
    parties.parties = [buildParty(status: PartyStatus.proposed)];
    await open(tester, const PartyScreen(partyId: 'p-1'));
    await tester.tap(find.text('Refuser'));
    await tester.pumpAndSettle();
    expect(parties.cancelled, isEmpty);

    await tester.tap(find.text('Refuser').last);
    await tester.pumpAndSettle();

    expect(parties.cancelled, ['p-1']);
  });

  testWidgets('the party screens fit a small phone with large letters', (tester) async {
    parties.parties = [buildParty(status: PartyStatus.proposed)];
    await open(tester, const PartyScreen(partyId: 'p-1'), size: const Size(320, 568), letters: 2);
    expect(tester.takeException(), isNull);

    await open(
      tester,
      PartyFormScreen(
        locationId: 'loc-1',
        terms: parties.terms,
        draft: PartyDraft(day: DateTime.utc(2026, 10, 12), guests: 45),
      ),
      size: const Size(320, 568),
      letters: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
