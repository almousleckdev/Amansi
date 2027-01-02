import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/presentation/screens/booking_form_screen.dart';
import 'package:user_app/features/booking/presentation/screens/booking_screen.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/restaurant/presentation/providers/restaurant_menu_provider.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../../core/platform/support/fake_sharing_actions.dart';
import '../../../support/chat_test_overrides.dart';
import '../../profile/support/fakes.dart';
import '../../restaurant/support/fakes.dart';
import '../support/fakes.dart';

void main() {
  late FakeBookingRepository repository;

  setUp(() => repository = FakeBookingRepository()..bookings = [buildBooking(status: BookingStatus.accepted)]);

  late FakeChatApi chat;
  late FakeSharingActions external;

  Future<void> open(WidgetTester tester, {TargetPlatform platform = TargetPlatform.android}) async {
    external = FakeSharingActions();
    chat = FakeChatApi()..detail = chatConversation(id: 'chat-1', name: 'Chez Fatou', orderReference: null);
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isSignedInProvider.overrideWithValue(true),
          ...chatTestOverrides(api: chat),
          externalActionsProvider.overrideWithValue(external),
          bookingRepositoryProvider.overrideWithValue(repository),
          customerProfileRepositoryProvider.overrideWithValue(
            FakeCustomerProfileRepository(
              profile: const CustomerProfileDto(id: 'u1', phoneNumber: '+22370000001'),
            ),
          ),
          restaurantMenuProvider.overrideWith((ref, locationId) async => buildMenu(location: buildLocation())),
        ],
        child: MaterialApp(
          theme: ThemeData(platform: platform),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => const BookingScreen(bookingId: 'b-1'))),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  AppLocalizations l10nOf(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(BookingScreen)));

  Finder button(String label) => find.widgetWithText(AmansiButton, label);

  Finder contact(String label) =>
      find.byWidgetPredicate((widget) => widget is AmansiContactButton && widget.label == label);

  testWidgets('the customer says they are coming, once', (tester) async {
    await open(tester);
    expect(find.text('Chez Fatou'), findsOneWidget);

    await tester.tap(button('Je viens'));
    await tester.pumpAndSettle();

    expect(repository.bookings.single.confirmedByCustomer, isTrue);
    expect(button('Je viens'), findsNothing);
    expect(find.text('Vous avez confirmé votre venue.'), findsWidgets);
  });

  testWidgets('a refusal of the server is explained and the button stays', (tester) async {
    repository.confirmError = const ApiException(kind: ApiErrorKind.network);
    await open(tester);

    await tester.tap(button('Je viens'));
    await tester.pumpAndSettle();

    expect(find.text('Vous avez confirmé votre venue.'), findsNothing);
    expect(button('Je viens'), findsOneWidget);
  });

  testWidgets('a request without an answer cannot be confirmed yet', (tester) async {
    repository.bookings = [buildBooking()];
    await open(tester);

    expect(button('Je viens'), findsNothing);
  });

  testWidgets('the booking can be changed from here', (tester) async {
    await open(tester);

    await tester.tap(button('Modifier'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingFormScreen), findsOneWidget);
  });

  testWidgets('shows the day, the hours and the table, and says when the table changed', (tester) async {
    repository.bookings = [
      buildBooking(
        status: BookingStatus.accepted,
        tables: const [BookingTable(id: 't-8', number: 8, seats: 2, area: 'Terrasse')],
        tableChangedAt: DateTime.now().toUtc(),
      ),
    ];
    await open(tester);

    expect(find.byType(AmansiFactTiles), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Votre table a changé'), findsOneWidget);
    expect(find.textContaining("jusqu'à"), findsOneWidget);
  });

  testWidgets('nothing is said about a table that never changed', (tester) async {
    await open(tester);

    expect(find.text('Votre table a changé'), findsNothing);
  });

  testWidgets('lists the dishes and what is paid at the restaurant', (tester) async {
    repository.bookings = [
      buildBooking(items: [buildBookingItem(quantity: 3)]),
    ];
    await open(tester);

    expect(find.byType(BookingDishLine), findsOneWidget);
    expect(find.text('À payer sur place'), findsOneWidget);
  });

  testWidgets('the customer writes to the restaurant and finds the way', (tester) async {
    await open(tester);

    await tester.tap(contact('Itinéraire'));
    await tester.pumpAndSettle();
    expect(external.directions, hasLength(1));

    await tester.tap(contact('Message'));
    await tester.pumpAndSettle();
    expect(chat.calls, contains('booking:b-1'));
  });

  testWidgets('changing a booking opens the form with its details and confirms the changes', (tester) async {
    repository.bookings = [buildBooking(id: 'b-1', note: 'Un gâteau')];
    await open(tester);
    final l10n = l10nOf(tester);

    await tester.tap(find.text(l10n.bookingEditAction));
    await tester.pumpAndSettle();

    expect(find.text(l10n.editBookingTitle), findsOneWidget);
    expect(find.text('Un gâteau'), findsOneWidget);

    await tester.tap(find.widgetWithText(AmansiButton, l10n.bookingSaveChangesAction));
    await tester.pumpAndSettle();

    expect(repository.revised.keys, ['b-1']);
    expect(repository.created, isEmpty);
    expect(find.byType(BookingFormScreen), findsNothing);
    expect(find.text(l10n.bookingChangesSentMessage), findsOneWidget);
  });

  group('cancelling', () {
    Future<FakeBookingRepository> openSheet(
      WidgetTester tester, {
      TargetPlatform platform = TargetPlatform.android,
    }) async {
      repository.bookings = [buildBooking(id: 'b-1')];
      await open(tester, platform: platform);
      await tester.tap(find.text(l10nOf(tester).bookingCancelShortAction));
      await tester.pumpAndSettle();
      return repository;
    }

    Finder confirmButton(WidgetTester tester) =>
        find.widgetWithText(AmansiButton, l10nOf(tester).bookingCancelAction).last;

    testWidgets('asks why and cannot be confirmed without a reason', (tester) async {
      final repository = await openSheet(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.bookingCancelTitle), findsOneWidget);
      expect(tester.widget<AmansiButton>(confirmButton(tester)).onPressed, isNull);
      expect(repository.cancelled, isEmpty);
    });

    testWidgets('a reason that is only spaces does not count', (tester) async {
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();

      expect(tester.widget<AmansiButton>(confirmButton(tester)).onPressed, isNull);
    });

    testWidgets('a written reason cancels the booking and sends that reason', (tester) async {
      final repository = await openSheet(tester);

      await tester.enterText(find.byType(TextField), '  Un imprévu au travail  ');
      await tester.pumpAndSettle();
      await tester.tap(confirmButton(tester));
      await tester.pumpAndSettle();

      expect(repository.cancelled, {'b-1': 'Un imprévu au travail'});
      expect(find.text(l10nOf(tester).bookingCancelledMessage), findsOneWidget);
    });

    testWidgets('a quick reason fills the field and can be confirmed', (tester) async {
      final repository = await openSheet(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.bookingReasonFoundAnotherPlace));
      await tester.pumpAndSettle();
      await tester.tap(confirmButton(tester));
      await tester.pumpAndSettle();

      expect(repository.cancelled, {'b-1': l10n.bookingReasonFoundAnotherPlace});
    });

    testWidgets('keeping the booking does not cancel it', (tester) async {
      final repository = await openSheet(tester);

      await tester.tap(find.text(l10nOf(tester).bookingKeepAction));
      await tester.pumpAndSettle();

      expect(repository.cancelled, isEmpty);
      expect(find.text(l10nOf(tester).bookingCancelTitle), findsNothing);
    });

    testWidgets('shows a localized message when the booking can no longer be cancelled', (tester) async {
      repository.bookings = [buildBooking(id: 'b-1')];
      repository.cancelError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'BOOKING_PASSED');
      await open(tester);
      await tester.tap(find.text(l10nOf(tester).bookingCancelShortAction));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Un imprévu');
      await tester.pumpAndSettle();
      await tester.tap(confirmButton(tester));
      await tester.pumpAndSettle();

      expect(find.text(l10nOf(tester).bookingErrorPassed), findsOneWidget);
    });

    testWidgets('uses a Material bottom sheet and the shared reason rows on Android', (tester) async {
      await openSheet(tester);

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(CupertinoPopupSurface), findsNothing);
      expect(find.byType(AmansiSelectionTile), findsNWidgets(4));
    });

    testWidgets('uses a Cupertino popup and Cupertino controls on iOS', (tester) async {
      await openSheet(tester, platform: TargetPlatform.iOS);

      expect(find.byType(CupertinoPopupSurface), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(ActionChip), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
    });
  });

  group('deleting', () {
    BookingDto past(String id, BookingStatus status) =>
        buildBooking(id: id, status: status, startsAt: DateTime.now().toUtc().subtract(const Duration(days: 2)));

    for (final (name, booking) in [
      ('visited', past('b-1', BookingStatus.accepted)),
      ('cancelled', buildBooking(status: BookingStatus.cancelled)),
      ('declined', buildBooking(status: BookingStatus.declined, reason: 'Complet')),
    ]) {
      testWidgets('a $name booking can be deleted, not changed', (tester) async {
        repository.bookings = [booking];
        await open(tester);

        expect(button('Supprimer'), findsOneWidget);
        expect(button('Modifier'), findsNothing);
        expect(contact('Message'), findsNothing);
      });
    }

    testWidgets('a booking still to come cannot be deleted', (tester) async {
      await open(tester);

      expect(button('Supprimer'), findsNothing);
      expect(button('Modifier'), findsOneWidget);
    });

    testWidgets('asks first, then deletes the booking and removes it from the list', (tester) async {
      repository.bookings = [buildBooking(id: 'b-1', status: BookingStatus.cancelled)];
      await open(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.bookingDeleteAction));
      await tester.pumpAndSettle();
      expect(find.text(l10n.bookingDeleteTitle), findsOneWidget);
      expect(repository.deleted, isEmpty);

      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.bookingDeleteAction)));
      await tester.pumpAndSettle();

      expect(repository.deleted, ['b-1']);
      expect(find.byType(BookingScreen), findsNothing);
      expect(find.text(l10n.bookingDeletedMessage), findsOneWidget);
    });

    testWidgets('declining the confirmation keeps the booking', (tester) async {
      repository.bookings = [buildBooking(id: 'b-1', status: BookingStatus.cancelled)];
      await open(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.bookingDeleteAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.cancelAction));
      await tester.pumpAndSettle();

      expect(repository.deleted, isEmpty);
      expect(find.text('Annulée'), findsOneWidget);
    });

    testWidgets('shows a message when the booking can no longer be deleted', (tester) async {
      repository.bookings = [buildBooking(id: 'b-1', status: BookingStatus.cancelled)];
      repository.deleteError = const ApiException(kind: ApiErrorKind.network);
      await open(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.bookingDeleteAction));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.bookingDeleteAction)));
      await tester.pumpAndSettle();

      expect(find.text(l10n.bookingDeletedMessage), findsNothing);
      expect(find.text('Annulée'), findsOneWidget);
    });

    testWidgets('uses a Cupertino dialog on iOS', (tester) async {
      repository.bookings = [buildBooking(id: 'b-1', status: BookingStatus.cancelled)];
      await open(tester, platform: TargetPlatform.iOS);

      await tester.tap(find.text(l10nOf(tester).bookingDeleteAction));
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  testWidgets('a past booking is booked again with the same people and occasion', (tester) async {
    repository.bookings = [
      buildBooking(status: BookingStatus.accepted, startsAt: DateTime.now().toUtc().subtract(const Duration(days: 4))),
    ];
    await open(tester);

    await tester.tap(find.widgetWithText(AmansiButton, 'Réserver à nouveau'));
    await tester.pumpAndSettle();

    final draft = tester.widget<BookingFormScreen>(find.byType(BookingFormScreen)).draft;
    expect((draft.partySize, draft.occasion, draft.hasAvailableSlot), (4, Occasion.birthday, false));
  });
}
