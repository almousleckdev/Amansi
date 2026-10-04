import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/data/booking_dtos.dart';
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
  String locale = 'fr',
}) async {
  tester.view.physicalSize = const Size(800, 3600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        bookingRepositoryProvider.overrideWithValue(repository),
        customerProfileRepositoryProvider.overrideWithValue(
          FakeCustomerProfileRepository(profile: const CustomerProfileDto(id: 'u1', phoneNumber: '+22370000001')),
        ),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        locale: Locale(locale),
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

Future<void> _chooseDate(WidgetTester tester) async {
  await tester.tap(find.text(_l10n(tester).bookingChooseDate));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> _fillAndChooseSlot(WidgetTester tester, {int hour = 19}) async {
  await _chooseDate(tester);
  await tester.tap(find.text('$hour:00'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('says so when the restaurant does not take bookings', (tester) async {
    await _pump(tester, FakeBookingRepository(), acceptsBookings: false);

    expect(find.text(_l10n(tester).bookingNotAcceptingMessage), findsOneWidget);
    expect(find.text(_l10n(tester).bookingSendAction), findsNothing);
  });

  testWidgets('shows the form with the phone filled in from the profile', (tester) async {
    await _pump(tester, FakeBookingRepository());

    expect(find.text(_l10n(tester).newBookingTitle), findsOneWidget);
    expect(find.text('70000001'), findsOneWidget);
    expect(find.text(_l10n(tester).bookingPickDateFirst), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton).last).onPressed, isNull);
  });

  testWidgets('choosing a date lists the slots and greys out the ones that are full', (tester) async {
    await _pump(tester, FakeBookingRepository());

    await _chooseDate(tester);

    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('19:00'), findsOneWidget);
    expect(tester.widget<ActionChip>(find.widgetWithText(ActionChip, '19:00')).onPressed, isNotNull);
    expect(tester.widget<ActionChip>(find.widgetWithText(ActionChip, '20:00')).onPressed, isNull);
  });

  testWidgets('shows a message when no table is open that day', (tester) async {
    final repository = FakeBookingRepository()..slots = [];
    await _pump(tester, repository);

    await _chooseDate(tester);

    expect(find.text(_l10n(tester).bookingNoSlotsMessage), findsOneWidget);
  });

  testWidgets('changing the number of guests asks for the slots again with that number', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);
    await _chooseDate(tester);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();

    expect(repository.requestedPartySizes.last, 3);
  });

  testWidgets('sends the request once a slot is chosen, then confirms and clears the form', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);
    await _fillAndChooseSlot(tester);
    await tester.tap(find.text(_l10n(tester).occasionBirthday));
    await tester.pumpAndSettle();

    final send = find.widgetWithText(ElevatedButton, _l10n(tester).bookingSendAction);
    expect(tester.widget<ElevatedButton>(send).onPressed, isNotNull);
    await tester.tap(send);
    await tester.pumpAndSettle();

    final request = repository.created.single;
    expect(request.locationId, 'loc-1');
    expect(request.time, '19:00');
    expect(request.partySize, 2);
    expect(request.occasion, Occasion.birthday);
    expect(request.contactPhone, '+22370000001');
    expect(find.text(_l10n(tester).bookingSentMessage), findsOneWidget);
    expect(find.text(_l10n(tester).bookingChooseDate), findsOneWidget);
  });

  testWidgets('shows a localized message when the restaurant refuses the time', (tester) async {
    final repository = FakeBookingRepository()
      ..createError = const ApiException(
        kind: ApiErrorKind.domainRuleViolated,
        code: 'BOOKING_SLOT_FULL',
        detail: 'this time slot is full',
      );
    await _pump(tester, repository);
    await _fillAndChooseSlot(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, _l10n(tester).bookingSendAction));
    await tester.pumpAndSettle();

    expect(find.text(_l10n(tester).bookingErrorSlotFull), findsOneWidget);
    expect(find.text('this time slot is full'), findsNothing);
    expect(find.text(_l10n(tester).bookingSentMessage), findsNothing);
  });

  testWidgets('a dish chosen in advance appears with its price and the estimated total', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);

    await tester.tap(find.text(_l10n(tester).bookingAddDishAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton).last);
    await tester.pumpAndSettle();

    expect(find.text('1 × Water'), findsOneWidget);
    expect(find.textContaining(_l10n(tester).bookingEstimatedTotal), findsOneWidget);
  });

  Future<void> addWater(WidgetTester tester) async {
    await tester.tap(find.text(_l10n(tester).bookingAddDishAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a dish added in advance can be removed again', (tester) async {
    await _pump(tester, FakeBookingRepository());
    await addWater(tester);
    expect(find.text('1 × Water'), findsOneWidget);

    await tester.tap(find.text(_l10n(tester).bookingRemoveDishAction));
    await tester.pumpAndSettle();

    expect(find.text('1 × Water'), findsNothing);
    expect(find.textContaining(_l10n(tester).bookingEstimatedTotal), findsNothing);
  });

  testWidgets('the dish chosen in advance travels with the request', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);
    await _fillAndChooseSlot(tester);
    await addWater(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, _l10n(tester).bookingSendAction));
    await tester.pumpAndSettle();

    final item = repository.created.single.items.single;
    expect(item.productId, 'p-2');
    expect(item.quantity, 1);
  });

  testWidgets('lists my bookings here with their status and the reason for a refusal', (tester) async {
    final repository = FakeBookingRepository()
      ..bookings = [
        buildBooking(id: 'b-1', status: BookingStatus.accepted),
        buildBooking(id: 'b-2', status: BookingStatus.declined, reason: 'Complet ce soir'),
      ];
    await _pump(tester, repository);

    expect(find.text(_l10n(tester).myBookingsTitle), findsOneWidget);
    expect(find.text(_l10n(tester).bookingStatusAccepted), findsOneWidget);
    expect(find.text(_l10n(tester).bookingStatusDeclined), findsOneWidget);
    expect(find.text(_l10n(tester).bookingReasonLabel('Complet ce soir')), findsOneWidget);
  });

  testWidgets('only an open booking in the future can be cancelled', (tester) async {
    final repository = FakeBookingRepository()
      ..bookings = [
        buildBooking(id: 'b-1', status: BookingStatus.pending),
        buildBooking(id: 'b-2', status: BookingStatus.cancelled),
        buildBooking(id: 'b-3', status: BookingStatus.accepted, startsAt: DateTime.now().toUtc().subtract(const Duration(days: 1))),
      ];
    await _pump(tester, repository);

    expect(find.text(_l10n(tester).bookingCancelAction), findsOneWidget);
  });

  testWidgets('cancelling asks first and then cancels the booking', (tester) async {
    final repository = FakeBookingRepository()..bookings = [buildBooking(id: 'b-1')];
    await _pump(tester, repository);

    await tester.tap(find.text(_l10n(tester).bookingCancelAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n(tester).bookingCancelTitle), findsOneWidget);
    expect(repository.cancelled, isEmpty);

    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(_l10n(tester).bookingCancelAction)));
    await tester.pumpAndSettle();

    expect(repository.cancelled, ['b-1']);
    expect(find.text(_l10n(tester).myBookingsTitle), findsNothing);
  });

  testWidgets('keeping the booking does not cancel it', (tester) async {
    final repository = FakeBookingRepository()..bookings = [buildBooking(id: 'b-1')];
    await _pump(tester, repository);

    await tester.tap(find.text(_l10n(tester).bookingCancelAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n(tester).bookingKeepAction));
    await tester.pumpAndSettle();

    expect(repository.cancelled, isEmpty);
  });

  testWidgets('uses a Cupertino date wheel and Cupertino controls on iOS only', (tester) async {
    await _pump(tester, FakeBookingRepository(), platform: TargetPlatform.iOS);

    await tester.tap(find.text(_l10n(tester).bookingChooseDate));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(find.byType(ActionChip), findsNothing);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('uses the Material date dialog and chips on Android only', (tester) async {
    await _pump(tester, FakeBookingRepository());

    await tester.tap(find.text(_l10n(tester).bookingChooseDate));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(find.byType(CupertinoDatePicker), findsNothing);
    expect(find.byType(ActionChip), findsWidgets);
  });
}
