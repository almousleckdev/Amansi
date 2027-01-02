import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/payment/presentation/providers/payment_providers.dart';
import 'package:user_app/features/profile/presentation/providers/customer_profile_provider.dart';
import 'package:user_app/features/restaurant/presentation/providers/restaurant_menu_provider.dart';
import 'package:user_app/features/table_visit/data/table_dto.dart';
import 'package:user_app/features/table_visit/presentation/open_table_visit.dart';
import 'package:user_app/features/table_visit/presentation/table_route.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../booking/support/fakes.dart';
import '../../checkout/support/fakes.dart';
import '../../home/support/fakes.dart';
import '../../restaurant/support/fakes.dart';
import 'awa_profile_notifier.dart';
import 'fake_table_visit_repository.dart';

class TableHarness {
  final FakeStorefrontRepository storefront = FakeStorefrontRepository()
    ..table = TableDto(number: 5, takesOrders: true, location: buildLocation())
    ..menu = buildMenu(menuGroups: const [], uncategorized: [buildProduct()]);
  final FakeTableVisitRepository visits = FakeTableVisitRepository();
  final FakePaymentRepository payments = FakePaymentRepository();
  final FakeBookingRepository bookings = FakeBookingRepository();
  bool signedIn = true;

  Future<void> start(WidgetTester tester, {Widget? home, Size size = const Size(400, 900), double letters = 1}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = letters;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storefrontRepositoryProvider.overrideWithValue(storefront),
          tableVisitRepositoryProvider.overrideWithValue(visits),
          restaurantMenuProvider.overrideWith((ref, locationId) => storefront.fetchMenu(locationId)),
          bookingRepositoryProvider.overrideWithValue(bookings),
          paymentRepositoryProvider.overrideWithValue(payments),
          cardPaymentLauncherProvider.overrideWithValue(FakeCardPaymentLauncher()),
          isSignedInProvider.overrideWithValue(signedIn),
          customerProfileProvider.overrideWith(AwaProfileNotifier.new),
          clockProvider.overrideWithValue(() => DateTime.utc(2026)),
        ],
        child: MaterialApp(
          theme: AmansiTheme.material(),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: home),
          onGenerateRoute: tableRouteOf,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  }

  Future<void> openVisit(WidgetTester tester, {Size size = const Size(400, 900), double letters = 1}) async {
    await start(tester, size: size, letters: letters);
    openTableVisit(tester.element(find.byType(Scaffold).first), 'visit-1');
    await tester.pumpAndSettle();
  }

  Future<void> scan(WidgetTester tester, {Size size = const Size(400, 900), double letters = 1}) async {
    await start(tester, size: size, letters: letters);
    unawaited(tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/t/abc123'));
    await tester.pumpAndSettle();
  }
}
