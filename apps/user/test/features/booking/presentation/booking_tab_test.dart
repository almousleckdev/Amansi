import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/data/booking_status.dart';
import 'package:user_app/features/booking/data/booking_item_dto.dart';
import 'package:user_app/features/booking/data/booking_dto.dart';
import 'package:user_app/features/booking/presentation/screens/booking_form_screen.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_tab.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../profile/support/fakes.dart';
import '../../restaurant/support/fakes.dart';
import '../support/fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  FakeBookingRepository repository, {
  bool acceptsBookings = true,
  TargetPlatform platform = TargetPlatform.android,
}) async {
  tester.view.physicalSize = const Size(800, 3600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isSignedInProvider.overrideWithValue(true),
        bookingRepositoryProvider.overrideWithValue(repository),
        customerProfileRepositoryProvider.overrideWithValue(
          FakeCustomerProfileRepository(
            profile: const CustomerProfileDto(id: 'u1', phoneNumber: '+22370000001'),
          ),
        ),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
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

Future<void> _sendNewRequest(WidgetTester tester) async {
  final l10n = _l10n(tester);
  await tester.tap(find.text(l10n.bookingHeroAction));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.bookingChooseDate));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('19:00'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(AmansiButton, l10n.bookingSendAction));
  await tester.pumpAndSettle();
}

Finder _reasonField() => find.byType(TextField);

void main() {
  testWidgets('says so when the restaurant does not take bookings', (tester) async {
    await _pump(tester, FakeBookingRepository(), acceptsBookings: false);

    expect(find.text(_l10n(tester).bookingNotAcceptingMessage), findsOneWidget);
    expect(find.text(_l10n(tester).bookingHeroAction), findsNothing);
  });

  testWidgets('invites the customer to reserve a table', (tester) async {
    await _pump(tester, FakeBookingRepository());
    final l10n = _l10n(tester);

    expect(find.text(l10n.bookingHeroTitle), findsOneWidget);
    expect(find.text(l10n.bookingHeroSubtitle), findsOneWidget);
    expect(find.text(l10n.bookingHeroAction), findsOneWidget);
  });

  testWidgets('opens the booking form with the phone from the profile', (tester) async {
    await _pump(tester, FakeBookingRepository());

    await tester.tap(find.text(_l10n(tester).bookingHeroAction));
    await tester.pumpAndSettle();

    expect(find.byType(BookingFormScreen), findsOneWidget);
    expect(find.text('70000001'), findsOneWidget);
  });

  testWidgets('after a request is sent it returns to the tab, confirms and reloads the bookings', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);

    await _sendNewRequest(tester);

    expect(repository.created, hasLength(1));
    expect(find.byType(BookingFormScreen), findsNothing);
    expect(find.text(_l10n(tester).bookingSentMessage), findsOneWidget);
  });

  testWidgets('lists upcoming and past bookings with their status and the reason for a refusal', (tester) async {
    final repository = FakeBookingRepository()
      ..bookings = [
        buildBooking(id: 'b-1', status: BookingStatus.accepted),
        buildBooking(id: 'b-2', status: BookingStatus.declined, reason: 'Complet ce soir'),
      ];
    await _pump(tester, repository);
    final l10n = _l10n(tester);

    expect(find.text(l10n.bookingUpcomingTitle), findsOneWidget);
    expect(find.text(l10n.bookingPastTitle), findsOneWidget);
    expect(find.text(l10n.bookingStatusAccepted), findsOneWidget);
    expect(find.text(l10n.bookingStatusDeclined), findsOneWidget);
    expect(find.text(l10n.bookingReasonLabel('Complet ce soir')), findsOneWidget);
  });

  testWidgets('shows no list headings when there are no bookings', (tester) async {
    await _pump(tester, FakeBookingRepository());

    expect(find.text(_l10n(tester).bookingUpcomingTitle), findsNothing);
    expect(find.text(_l10n(tester).bookingPastTitle), findsNothing);
  });

  testWidgets('summarises the dishes ordered in advance on a booking', (tester) async {
    final repository = FakeBookingRepository()
      ..bookings = [
        buildBooking(
          items: [
            BookingItemDto(
              productId: 'p-1',
              productName: 'Poulet braisé',
              optionIds: const [],
              optionNames: const [],
              quantity: 3,
              unitPrice: xof(2000),
              lineTotal: xof(6000),
            ),
          ],
        ),
      ];
    await _pump(tester, repository);

    expect(find.textContaining('3 plats'), findsOneWidget);
  });

  testWidgets('only an open booking in the future can be changed or cancelled', (tester) async {
    final repository = FakeBookingRepository()
      ..bookings = [
        buildBooking(id: 'b-1', status: BookingStatus.pending),
        buildBooking(id: 'b-2', status: BookingStatus.cancelled),
        buildBooking(
          id: 'b-3',
          status: BookingStatus.accepted,
          startsAt: DateTime.now().toUtc().subtract(const Duration(days: 1)),
        ),
      ];
    await _pump(tester, repository);

    expect(find.text(_l10n(tester).bookingEditAction), findsOneWidget);
    expect(find.text(_l10n(tester).bookingCancelShortAction), findsOneWidget);
  });

  testWidgets('changing a booking opens the form with its details and confirms the changes', (tester) async {
    final repository = FakeBookingRepository()..bookings = [buildBooking(id: 'b-1', note: 'Un gâteau')];
    await _pump(tester, repository);
    final l10n = _l10n(tester);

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
      final repository = FakeBookingRepository()..bookings = [buildBooking(id: 'b-1')];
      await _pump(tester, repository, platform: platform);
      await tester.tap(find.text(_l10n(tester).bookingCancelShortAction));
      await tester.pumpAndSettle();
      return repository;
    }

    Finder confirmButton(WidgetTester tester) =>
        find.widgetWithText(AmansiButton, _l10n(tester).bookingCancelAction).last;

    testWidgets('asks why and cannot be confirmed without a reason', (tester) async {
      final repository = await openSheet(tester);
      final l10n = _l10n(tester);

      expect(find.text(l10n.bookingCancelReasonTitle), findsOneWidget);
      expect(tester.widget<AmansiButton>(confirmButton(tester)).onPressed, isNull);
      expect(repository.cancelled, isEmpty);
    });

    testWidgets('a reason that is only spaces does not count', (tester) async {
      await openSheet(tester);

      await tester.enterText(_reasonField(), '   ');
      await tester.pumpAndSettle();

      expect(tester.widget<AmansiButton>(confirmButton(tester)).onPressed, isNull);
    });

    testWidgets('a written reason cancels the booking and sends that reason', (tester) async {
      final repository = await openSheet(tester);

      await tester.enterText(_reasonField(), '  Un imprévu au travail  ');
      await tester.pumpAndSettle();
      await tester.tap(confirmButton(tester));
      await tester.pumpAndSettle();

      expect(repository.cancelled, {'b-1': 'Un imprévu au travail'});
      expect(find.text(_l10n(tester).bookingCancelledMessage), findsOneWidget);
    });

    testWidgets('a quick reason fills the field and can be confirmed', (tester) async {
      final repository = await openSheet(tester);
      final l10n = _l10n(tester);

      await tester.tap(find.text(l10n.bookingReasonFoundAnotherPlace));
      await tester.pumpAndSettle();
      await tester.tap(confirmButton(tester));
      await tester.pumpAndSettle();

      expect(repository.cancelled, {'b-1': l10n.bookingReasonFoundAnotherPlace});
    });

    testWidgets('keeping the booking does not cancel it', (tester) async {
      final repository = await openSheet(tester);

      await tester.tap(find.text(_l10n(tester).bookingKeepAction));
      await tester.pumpAndSettle();

      expect(repository.cancelled, isEmpty);
      expect(find.text(_l10n(tester).bookingCancelReasonTitle), findsNothing);
    });

    testWidgets('shows a localized message when the booking can no longer be cancelled', (tester) async {
      final repository = FakeBookingRepository()
        ..bookings = [buildBooking(id: 'b-1')]
        ..cancelError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'BOOKING_PASSED');
      await _pump(tester, repository);
      await tester.tap(find.text(_l10n(tester).bookingCancelShortAction));
      await tester.pumpAndSettle();

      await tester.enterText(_reasonField(), 'Un imprévu');
      await tester.pumpAndSettle();
      await tester.tap(confirmButton(tester));
      await tester.pumpAndSettle();

      expect(find.text(_l10n(tester).bookingErrorPassed), findsOneWidget);
    });

    testWidgets('uses a Material bottom sheet and chips on Android', (tester) async {
      await openSheet(tester);

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(CupertinoPopupSurface), findsNothing);
      expect(find.byType(ActionChip), findsWidgets);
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

    testWidgets('a completed, cancelled or declined booking can be deleted', (tester) async {
      final repository = FakeBookingRepository()
        ..bookings = [
          past('b-1', BookingStatus.accepted),
          buildBooking(id: 'b-2', status: BookingStatus.cancelled),
          buildBooking(id: 'b-3', status: BookingStatus.declined, reason: 'Complet'),
        ];
      await _pump(tester, repository);

      expect(find.text(_l10n(tester).bookingDeleteAction), findsNWidgets(3));
    });

    testWidgets('a booking that is still open and in the future cannot be deleted', (tester) async {
      final repository = FakeBookingRepository()
        ..bookings = [
          buildBooking(id: 'b-1', status: BookingStatus.pending),
          buildBooking(id: 'b-2', status: BookingStatus.accepted),
        ];
      await _pump(tester, repository);

      expect(find.text(_l10n(tester).bookingDeleteAction), findsNothing);
    });

    testWidgets('asks first, then deletes the booking and removes it from the list', (tester) async {
      final repository = FakeBookingRepository()..bookings = [buildBooking(id: 'b-1', status: BookingStatus.cancelled)];
      await _pump(tester, repository);
      final l10n = _l10n(tester);

      await tester.tap(find.text(l10n.bookingDeleteAction));
      await tester.pumpAndSettle();
      expect(find.text(l10n.bookingDeleteTitle), findsOneWidget);
      expect(repository.deleted, isEmpty);

      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.bookingDeleteAction)));
      await tester.pumpAndSettle();

      expect(repository.deleted, ['b-1']);
      expect(find.text(l10n.bookingStatusCancelled), findsNothing);
      expect(find.text(l10n.bookingDeletedMessage), findsOneWidget);
    });

    testWidgets('declining the confirmation keeps the booking', (tester) async {
      final repository = FakeBookingRepository()..bookings = [buildBooking(id: 'b-1', status: BookingStatus.cancelled)];
      await _pump(tester, repository);
      final l10n = _l10n(tester);

      await tester.tap(find.text(l10n.bookingDeleteAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.cancelAction));
      await tester.pumpAndSettle();

      expect(repository.deleted, isEmpty);
      expect(find.text(l10n.bookingStatusCancelled), findsOneWidget);
    });

    testWidgets('shows a message when the booking can no longer be deleted', (tester) async {
      final repository = FakeBookingRepository()
        ..bookings = [buildBooking(id: 'b-1', status: BookingStatus.cancelled)]
        ..deleteError = const ApiException(kind: ApiErrorKind.network);
      await _pump(tester, repository);
      final l10n = _l10n(tester);

      await tester.tap(find.text(l10n.bookingDeleteAction));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.bookingDeleteAction)));
      await tester.pumpAndSettle();

      expect(find.text(l10n.bookingDeletedMessage), findsNothing);
      expect(find.text(l10n.bookingStatusCancelled), findsOneWidget);
    });

    testWidgets('uses a Cupertino dialog on iOS', (tester) async {
      final repository = FakeBookingRepository()..bookings = [buildBooking(id: 'b-1', status: BookingStatus.cancelled)];
      await _pump(tester, repository, platform: TargetPlatform.iOS);

      await tester.tap(find.text(_l10n(tester).bookingDeleteAction));
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  testWidgets('shows the pictures of the dishes ordered in advance on a booking', (tester) async {
    final repository = FakeBookingRepository()
      ..bookings = [
        buildBooking(
          items: [
            for (final name in ['A', 'B', 'C', 'D'])
              BookingItemDto(
                productId: name,
                productName: name,
                imageUrl: 'https://img.test/$name.png',
                optionIds: const [],
                optionNames: const [],
                quantity: 1,
                unitPrice: xof(1000),
                lineTotal: xof(1000),
              ),
          ],
        ),
      ];
    await _pump(tester, repository);

    expect(find.byType(AmansiImageTile), findsNWidgets(3));
  });
}
