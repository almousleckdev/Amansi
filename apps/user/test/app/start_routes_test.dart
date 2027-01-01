import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/app/session_gate.dart';
import 'package:user_app/app/start_routes.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/table_visit/data/table_dto.dart';
import 'package:user_app/features/table_visit/presentation/widgets/table_welcome_dialog.dart';
import 'package:user_app/features/table_visit/presentation/table_route.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../features/home/support/fakes.dart';
import '../features/restaurant/support/fakes.dart';

void main() {
  late FakeStorefrontRepository storefront;

  setUp(() => storefront = FakeStorefrontRepository()..table = TableDto(number: 5, location: buildLocation()));

  Future<void> openWith(WidgetTester tester, String link) async {
    tester.platformDispatcher.defaultRouteNameTestValue = link;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storefrontRepositoryProvider.overrideWithValue(storefront),
          hasStoredSessionProvider.overrideWith((ref) => Completer<bool>().future),
        ],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: tableRouteOf,
          onGenerateInitialRoutes: startRoutes,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final link in ['/t/abc123', 'https://naddinaexpress.com/t/abc123']) {
    testWidgets('a phone that opens the closed app with "$link" shows the table, over the home page', (tester) async {
      await openWith(tester, link);
      expect(find.byType(TableWelcomeDialog), findsOneWidget);
      expect(storefront.codesAsked, ['abc123']);

      Navigator.of(tester.element(find.byType(TableWelcomeDialog))).pop();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SessionGate), findsOneWidget);
    });
  }

  for (final link in ['/', '/orders']) {
    testWidgets('"$link" opens the home page alone', (tester) async {
      await openWith(tester, link);
      expect(find.byType(SessionGate), findsOneWidget);
      expect(find.byType(TableWelcomeDialog), findsNothing);
    });
  }
}
