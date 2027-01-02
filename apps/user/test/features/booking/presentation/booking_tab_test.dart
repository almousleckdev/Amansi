import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/presentation/screens/booking_form_screen.dart';
import 'package:user_app/features/booking/presentation/screens/booking_screen.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_moment_picker.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_row.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_tab.dart';
import 'package:user_app/features/booking/presentation/widgets/next_booking_card.dart';
import 'package:user_app/features/restaurant/presentation/providers/restaurant_menu_provider.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../../support/chat_test_overrides.dart';
import '../../profile/support/fakes.dart';
import '../../restaurant/support/fakes.dart';
import '../support/fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  FakeBookingRepository repository, {
  bool acceptsBookings = true,
  FakeChatApi? chat,
}) async {
  tester.view.physicalSize = const Size(800, 3600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isSignedInProvider.overrideWithValue(true),
        ...chatTestOverrides(api: chat),
        bookingRepositoryProvider.overrideWithValue(repository),
        restaurantMenuProvider.overrideWith((ref, locationId) async => buildMenu()),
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
        home: Scaffold(
          body: SingleChildScrollView(
            child: BookingTab(
              locationId: 'loc-1',
              menu: buildMenu(location: buildLocation(acceptsBookings: acceptsBookings)),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(BookingTab)));

Finder _button(String label) => find.widgetWithText(AmansiButton, label);

Finder _contact(String label) =>
    find.byWidgetPredicate((widget) => widget is AmansiContactButton && widget.label == label);

Future<void> _chooseHour(WidgetTester tester) async {
  await tester.tap(find.byType(BookingHourRow));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, '19:00'));
  await tester.pumpAndSettle();
}

Future<void> _addWater(WidgetTester tester) async {
  await tester.tap(find.text('Ajouter'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('dish-p-2')));
  await tester.pumpAndSettle();
  await tester.tap(_button('Ajouter à la réservation'));
  await tester.pumpAndSettle();
}

Finder _bookButton() => find.byWidgetPredicate(
  (widget) => widget is AmansiButton && widget.label.startsWith('Réserver ') && widget.label.endsWith('à 19:00'),
);

void main() {
  testWidgets('says so when the restaurant does not take bookings', (tester) async {
    await _pump(tester, FakeBookingRepository(), acceptsBookings: false);

    expect(find.text('Ce restaurant ne prend pas de réservation en ligne pour le moment.'), findsOneWidget);
    expect(find.byType(BookingMomentPicker), findsNothing);
  });

  testWidgets('opens the booking form with the phone from the profile', (tester) async {
    await _pump(tester, FakeBookingRepository());

    await _chooseHour(tester);
    await tester.tap(_bookButton());
    await tester.pumpAndSettle();

    expect(find.byType(BookingFormScreen), findsOneWidget);
    expect(find.text('70000001'), findsOneWidget);
  });

  testWidgets('after a request is sent it returns to the tab, confirms and reloads the bookings', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);

    await _chooseHour(tester);
    await tester.tap(_bookButton());
    await tester.pumpAndSettle();
    await tester.tap(_button('Envoyer la demande'));
    await tester.pumpAndSettle();

    expect(repository.created, hasLength(1));
    expect(find.byType(BookingFormScreen), findsNothing);
    expect(find.text(_l10n(tester).bookingSentMessage), findsOneWidget);
  });

  testWidgets('the guests, the day and the hour are chosen on the page itself', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);

    expect(find.byType(BookingDayRow), findsOneWidget);
    expect(tester.widget<AmansiButton>(_button(_l10n(tester).bookingMissingTime)).onPressed, isNull);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();
    await _chooseHour(tester);
    await tester.tap(_bookButton());
    await tester.pumpAndSettle();

    expect(repository.requestedPartySizes.last, 3);
    expect(find.textContaining('3 personnes'), findsOneWidget);
    expect(find.textContaining('à 19:00'), findsOneWidget);
  });

  testWidgets('a full hour is not offered', (tester) async {
    await _pump(tester, FakeBookingRepository());

    await tester.tap(find.byType(BookingHourRow));
    await tester.pumpAndSettle();

    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('20:00'), findsNothing);
  });

  testWidgets('after a request is sent the choice starts again', (tester) async {
    await _pump(tester, FakeBookingRepository());
    await _chooseHour(tester);
    await tester.tap(_bookButton());
    await tester.pumpAndSettle();
    await tester.tap(_button('Envoyer la demande'));
    await tester.pumpAndSettle();

    expect(_bookButton(), findsNothing);
  });

  testWidgets('the next booking comes first, with its table, a message and the way in', (tester) async {
    final soon = DateTime.now().toUtc().add(const Duration(days: 1));
    final chat = FakeChatApi()..detail = chatConversation(id: 'chat-1', name: 'Chez Fatou', orderReference: null);
    final repository = FakeBookingRepository()
      ..bookings = [
        buildBooking(id: 'later'),
        buildBooking(
          id: 'soon',
          status: BookingStatus.accepted,
          startsAt: soon,
          tables: const [BookingTable(id: 't-6', number: 6, seats: 4)],
        ),
        buildBooking(id: 'old', status: BookingStatus.declined, reason: 'Complet ce soir'),
      ];
    await _pump(tester, repository, chat: chat);

    expect(tester.widget<NextBookingCard>(find.byType(NextBookingCard)).booking.id, 'soon');
    expect(find.textContaining('able 6'), findsOneWidget);
    expect(find.text('Vos autres réservations'), findsOneWidget);
    expect(tester.widgetList<BookingRow>(find.byType(BookingRow)).map((row) => row.booking.id), ['later']);
    expect(find.text('Motif : Complet ce soir'), findsNothing);

    await tester.tap(_contact('Message'));
    await tester.pumpAndSettle();
    expect(chat.calls, contains('booking:soon'));
  });

  testWidgets('a booking opens its own page', (tester) async {
    await _pump(tester, FakeBookingRepository()..bookings = [buildBooking()]);

    await tester.tap(_button('Voir ma réservation'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingScreen), findsOneWidget);
  });

  testWidgets('dishes and a word for the restaurant are offered before any hour is chosen', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);
    expect(find.text('Plats commandés d\'avance'), findsOneWidget);
    expect(find.text('Un mot pour le restaurant'), findsOneWidget);

    await tester.enterText(find.byType(AmansiTextField), 'Une table calme');
    await _addWater(tester);
    await _chooseHour(tester);
    await tester.tap(_bookButton());
    await tester.pumpAndSettle();
    expect(find.text('Une table calme'), findsOneWidget);
    await tester.tap(_button('Envoyer la demande'));
    await tester.pumpAndSettle();

    final sent = repository.created.single.details;
    expect(sent.note, 'Une table calme');
    expect(sent.items.single.productId, 'p-2');
    expect(find.text('Une table calme'), findsNothing);
  });

  testWidgets('without any booking there is only the choice', (tester) async {
    await _pump(tester, FakeBookingRepository());

    expect(find.byType(NextBookingCard), findsNothing);
    expect(find.text('Vos autres réservations'), findsNothing);
  });
}
