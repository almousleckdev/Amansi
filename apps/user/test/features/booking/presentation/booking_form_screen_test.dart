import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/application/booking_draft.dart';
import 'package:user_app/features/booking/presentation/screens/booking_form_screen.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_moment_picker.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../restaurant/support/fakes.dart';
import '../support/fakes.dart';

class _Run {
  bool? result;
}

Future<_Run> _pump(
  WidgetTester tester,
  FakeBookingRepository repository, {
  BookingDto? existing,
  TargetPlatform platform = TargetPlatform.android,
  String initialPhone = '70000001',
}) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final run = _Run();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [bookingRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: AmansiTextButton(
                label: 'open',
                onPressed: () async {
                  run.result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => BookingFormScreen(
                        locationId: 'loc-1',
                        menu: buildMenu(),
                        draft: existing == null
                            ? BookingDraft(contactPhone: initialPhone)
                            : BookingDraft.fromBooking(existing),
                        existing: existing,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return run;
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(BookingFormScreen)));

Finder _sendButton(WidgetTester tester, {bool editing = false}) {
  final l10n = _l10n(tester);
  return find.widgetWithText(AmansiButton, editing ? l10n.bookingSaveChangesAction : l10n.bookingSendAction);
}

bool _enabled(WidgetTester tester, Finder button) => tester.widget<AmansiButton>(button).onPressed != null;

Future<void> _chooseSlot(WidgetTester tester, {String time = '19:00'}) async {
  await tester.tap(find.text(time));
  await tester.pumpAndSettle();
}

Future<void> _changeMoment(WidgetTester tester) async {
  await tester.tap(find.text(_l10n(tester).bookingChangeAction));
  await tester.pumpAndSettle();
}

Future<void> _addWater(WidgetTester tester) async {
  await tester.tap(find.text(_l10n(tester).bookingAddDishAction));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('booking-dish-p-2')));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(AmansiButton, 'Ajouter à la réservation'));
  await tester.pumpAndSettle();
}

bool _selected(WidgetTester tester, String time) =>
    tester.widget<BookingTimeSlotChip>(find.widgetWithText(BookingTimeSlotChip, time)).selected;

void main() {
  testWidgets('does not show the country code on the contact phone', (tester) async {
    await _pump(tester, FakeBookingRepository());

    expect(find.text('+223'), findsNothing);
    expect(find.textContaining('+223'), findsNothing);
  });

  testWidgets('fills the phone in from the profile', (tester) async {
    await _pump(tester, FakeBookingRepository());

    expect(find.text('70000001'), findsOneWidget);
  });

  testWidgets('asks for a contact phone when it is missing or invalid', (tester) async {
    await _pump(tester, FakeBookingRepository(), initialPhone: '');
    await _chooseSlot(tester);
    final l10n = _l10n(tester);

    expect(_enabled(tester, _sendButton(tester)), isFalse);
    expect(find.text(l10n.bookingMissingPhone), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '70000002');
    await tester.pumpAndSettle();

    expect(_enabled(tester, _sendButton(tester)), isTrue);
  });

  testWidgets('says so when no table is open that day', (tester) async {
    await _pump(tester, FakeBookingRepository()..slots = []);

    expect(find.text(_l10n(tester).bookingNoSlotsMessage), findsOneWidget);
  });

  testWidgets('changing the guests asks for the times again and keeps the chosen time when it is still open', (
    tester,
  ) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);
    await _chooseSlot(tester);
    await _changeMoment(tester);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();

    expect(repository.requestedPartySizes.last, 3);
    expect(_selected(tester, '19:00'), isTrue);
    expect(_enabled(tester, _sendButton(tester)), isTrue);
    expect(find.text(_l10n(tester).bookingMissingTime), findsNothing);
  });

  testWidgets('adding guests drops the chosen time and says why when that time is full for the bigger party', (
    tester,
  ) async {
    final repository = FakeBookingRepository()
      ..slotsForParty = (party) => [buildSlot(hour: 12), buildSlot(hour: 19, available: party <= 2)];
    await _pump(tester, repository);
    await _chooseSlot(tester);
    await _changeMoment(tester);
    expect(_selected(tester, '19:00'), isTrue);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    expect(find.text(l10n.bookingTimeUnavailableForGuests(3)), findsOneWidget);
    expect(_selected(tester, '19:00'), isFalse);
    expect(_enabled(tester, _sendButton(tester)), isFalse);
    expect(find.text(l10n.bookingMissingTime), findsOneWidget);

    await tester.tap(find.text('12:00'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.bookingTimeUnavailableForGuests(3)), findsNothing);
    expect(_enabled(tester, _sendButton(tester)), isTrue);
  });

  testWidgets('a failed availability lookup does not leave the request blocked on checking', (tester) async {
    final repository = FakeBookingRepository()
      ..slotsForParty = (party) {
        if (party > 2) throw Exception('offline');
        return [buildSlot(hour: 19)];
      };
    await _pump(tester, repository);
    await _chooseSlot(tester);
    await _changeMoment(tester);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    expect(find.text(l10n.bookingCheckingAvailability), findsNothing);
    expect(_enabled(tester, _sendButton(tester)), isTrue);
  });

  testWidgets('going to a party and back keeps the time without asking for a new check', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);
    await _chooseSlot(tester);
    await _changeMoment(tester);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AmansiQuantityStepper.decrementKey));
    await tester.pumpAndSettle();

    expect(_selected(tester, '19:00'), isTrue);
    expect(_enabled(tester, _sendButton(tester)), isTrue);
  });

  testWidgets('sends the request with the occasion, the note and the phone, then closes with success', (tester) async {
    final repository = FakeBookingRepository();
    final run = await _pump(tester, repository);
    await _chooseSlot(tester);
    await tester.tap(find.text('Anniversaire'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '  Un gâteau  ');
    await tester.pumpAndSettle();

    await tester.tap(_sendButton(tester));
    await tester.pumpAndSettle();

    final request = repository.created.single;
    expect(request.locationId, 'loc-1');
    expect(request.details.time, '19:00');
    expect(request.details.partySize, 2);
    expect(request.details.occasion, Occasion.birthday);
    expect(request.details.note, 'Un gâteau');
    expect(request.details.contactPhone, '+22370000001');
    expect(find.byType(BookingFormScreen), findsNothing);
    expect(run.result, isTrue);
  });

  testWidgets('the note is optional', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);
    await _chooseSlot(tester);

    await tester.tap(_sendButton(tester));
    await tester.pumpAndSettle();

    expect(repository.created.single.details.note, isNull);
  });

  testWidgets('shows a localized message and stays open when the restaurant refuses the time', (tester) async {
    final repository = FakeBookingRepository()
      ..createError = const ApiException(
        kind: ApiErrorKind.domainRuleViolated,
        code: 'BOOKING_SLOT_FULL',
        detail: 'this time slot is full',
      );
    final run = await _pump(tester, repository);
    await _chooseSlot(tester);

    await tester.tap(_sendButton(tester));
    await tester.pumpAndSettle();

    expect(find.text(_l10n(tester).bookingErrorSlotFull), findsOneWidget);
    expect(find.text('this time slot is full'), findsNothing);
    expect(find.byType(BookingFormScreen), findsOneWidget);
    expect(run.result, isNull);
  });

  testWidgets('a dish chosen in advance appears with its price and the estimated total', (tester) async {
    await _pump(tester, FakeBookingRepository());

    await _addWater(tester);

    expect(find.text('Water'), findsOneWidget);
    expect(find.text('À payer sur place'), findsOneWidget);
  });

  testWidgets('a dish added in advance can be removed again', (tester) async {
    await _pump(tester, FakeBookingRepository());
    await _addWater(tester);

    await tester.tap(find.byTooltip(_l10n(tester).bookingRemoveDishAction));
    await tester.pumpAndSettle();

    expect(find.text('Water'), findsNothing);
    expect(find.text('À payer sur place'), findsNothing);
  });

  testWidgets('the dish chosen in advance travels with the request', (tester) async {
    final repository = FakeBookingRepository();
    await _pump(tester, repository);
    await _chooseSlot(tester);
    await _addWater(tester);

    await tester.tap(_sendButton(tester));
    await tester.pumpAndSettle();

    final item = repository.created.single.details.items.single;
    expect(item.productId, 'p-2');
    expect(item.quantity, 1);
  });

  group('changing an existing booking', () {
    BookingDto existing({BookingStatus status = BookingStatus.pending}) => buildBooking(
      status: status,
      startsAt: DateTime.now()
          .toUtc()
          .add(const Duration(days: 5))
          .copyWith(minute: 0, second: 0, millisecond: 0, microsecond: 0),
      partySize: 6,
      occasion: Occasion.anniversary,
      note: 'Près de la fenêtre',
    );

    testWidgets('opens with the current details and is ready to be sent', (tester) async {
      await _pump(tester, FakeBookingRepository(), existing: existing());
      final l10n = _l10n(tester);

      expect(find.text(l10n.editBookingTitle), findsOneWidget);
      expect(find.textContaining('6 personnes'), findsOneWidget);
      expect(find.text('Près de la fenêtre'), findsOneWidget);
      expect(find.text('70000001'), findsOneWidget);
      expect(_enabled(tester, _sendButton(tester, editing: true)), isTrue);
    });

    testWidgets('warns that changing an accepted booking asks the restaurant to confirm again', (tester) async {
      await _pump(tester, FakeBookingRepository(), existing: existing(status: BookingStatus.accepted));

      expect(find.text(_l10n(tester).bookingEditNotice), findsOneWidget);
    });

    testWidgets('does not show that warning for a booking still waiting for an answer', (tester) async {
      await _pump(tester, FakeBookingRepository(), existing: existing());

      expect(find.text(_l10n(tester).bookingEditNotice), findsNothing);
    });

    testWidgets('lists the times while ignoring the booking being changed', (tester) async {
      final repository = FakeBookingRepository();
      await _pump(tester, repository, existing: existing());
      await _changeMoment(tester);

      expect(repository.requestedExclusions, ['b-1']);
    });

    testWidgets('sends the changed time, guests, note and dishes to that booking and closes with success', (
      tester,
    ) async {
      final repository = FakeBookingRepository();
      final run = await _pump(tester, repository, existing: existing());
      await _changeMoment(tester);
      await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('12:00'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Une chaise bébé');
      await tester.pumpAndSettle();
      await _addWater(tester);

      await tester.tap(_sendButton(tester, editing: true));
      await tester.pumpAndSettle();

      final details = repository.revised['b-1']!;
      expect(details.time, '12:00');
      expect(details.partySize, 7);
      expect(details.note, 'Une chaise bébé');
      expect(details.items.single.productId, 'p-2');
      expect(repository.created, isEmpty);
      expect(run.result, isTrue);
    });

    testWidgets('shows a localized message and stays open when the change is refused', (tester) async {
      final repository = FakeBookingRepository()
        ..reviseError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'BOOKING_CLOSED');
      await _pump(tester, repository, existing: existing());

      await tester.tap(_sendButton(tester, editing: true));
      await tester.pumpAndSettle();

      expect(find.text(_l10n(tester).bookingErrorClosed), findsOneWidget);
      expect(find.byType(BookingFormScreen), findsOneWidget);
    });
  });

  testWidgets('asks for an hour first, then shows the choice in one line with a way to change it', (tester) async {
    await _pump(tester, FakeBookingRepository());
    final l10n = _l10n(tester);
    expect(_enabled(tester, _sendButton(tester)), isFalse);
    expect(find.text(l10n.bookingMissingTime), findsOneWidget);

    await _chooseSlot(tester);

    expect(find.byType(BookingMomentPicker), findsNothing);
    expect(find.textContaining('2 personnes'), findsOneWidget);
    expect(_enabled(tester, _sendButton(tester)), isTrue);

    await _changeMoment(tester);
    expect(find.byType(BookingMomentPicker), findsOneWidget);
  });
}
