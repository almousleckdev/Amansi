import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/booking/data/booking_repository.dart';
import 'package:user_app/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_row.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

Future<void> _pump(WidgetTester tester, BookingRepository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [bookingRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MyBookingsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<String> _shown(WidgetTester tester) => [
  for (final row in tester.widgetList<BookingRow>(find.byType(BookingRow, skipOffstage: false))) row.booking.id,
];

void main() {
  final now = DateTime.now().toUtc();

  testWidgets('bookings of every restaurant: the soonest first, then the past ones', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeBookingRepository()
      ..bookings = [
        buildBooking(id: 'later', startsAt: now.add(const Duration(days: 4))),
        buildBooking(id: 'soon', startsAt: now.add(const Duration(days: 1))),
        buildBooking(id: 'finished', status: BookingStatus.accepted, startsAt: now.subtract(const Duration(days: 3))),
        buildBooking(id: 'refused', status: BookingStatus.declined, reason: 'Complet ce soir'),
      ];
    await _pump(tester, repository);

    expect(_shown(tester), ['soon', 'later', 'finished', 'refused']);
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('Passées'), findsOneWidget);
    expect(find.text('Chez Fatou'), findsNWidgets(4));
    expect(repository.requestedPages.first, (locationId: null, page: 0));
  });

  testWidgets('older bookings load when the customer scrolls down', (tester) async {
    final repository = FakeBookingRepository()
      ..bookings = [
        for (var day = 1; day <= 25; day++)
          buildBooking(
            id: 'b$day',
            status: BookingStatus.accepted,
            startsAt: now.subtract(Duration(days: day)),
          ),
      ];
    await _pump(tester, repository);

    await tester.drag(find.byType(MyBookingsScreen), const Offset(0, -9000));
    await tester.pumpAndSettle();

    expect(repository.requestedPages.last.page, 1);
  });

  testWidgets('without any booking the way to book is explained', (tester) async {
    await _pump(tester, FakeBookingRepository());

    expect(find.text('Pas encore de réservation'), findsOneWidget);
  });

  testWidgets('without network the list can be tried again', (tester) async {
    await _pump(tester, FakeBookingRepository()..listError = const ApiException(kind: ApiErrorKind.network));

    expect(find.byType(ErrorRetryView), findsOneWidget);
  });
}
