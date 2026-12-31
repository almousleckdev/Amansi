import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/presentation/screens/booking_form_screen.dart';
import 'package:user_app/features/booking/presentation/screens/booking_screen.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/restaurant/presentation/providers/restaurant_menu_provider.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../profile/support/fakes.dart';
import '../../restaurant/support/fakes.dart';
import '../support/fakes.dart';

void main() {
  late FakeBookingRepository repository;

  setUp(() => repository = FakeBookingRepository()..bookings = [buildBooking(status: BookingStatus.accepted)]);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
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
          restaurantMenuProvider.overrideWith((ref, locationId) async => buildMenu(location: buildLocation())),
        ],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BookingScreen(bookingId: 'b-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(AmansiButton, label);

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
}
