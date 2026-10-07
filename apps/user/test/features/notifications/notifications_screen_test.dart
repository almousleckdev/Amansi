import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/notifications/data/notification_type.dart';
import 'package:user_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_notifications_repository.dart';

Future<void> _pump(WidgetTester tester, FakeNotificationsRepository repository) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [notificationsRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NotificationsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tells the customer what the restaurant did with the order', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(id: 'a'),
        buildNotification(
          id: 'b',
          type: NotificationType.orderRejected,
          params: {'orderReference': 'AMS-2', 'businessName': 'Chez Awa', 'reason': 'Plus de riz'},
        ),
        buildNotification(
          id: 'c',
          type: NotificationType.orderDelivered,
          params: {'orderReference': 'AMS-3', 'businessName': 'Chez Awa'},
        ),
      ];
    await _pump(tester, repository);

    expect(find.text('Commande acceptée'), findsOneWidget);
    expect(find.text('Chez Awa a accepté la commande AMS-1.'), findsOneWidget);
    expect(find.text('Commande refusée'), findsOneWidget);
    expect(find.text('Chez Awa : Plus de riz'), findsOneWidget);
    expect(find.text('La commande AMS-3 a été livrée. Bon appétit !'), findsOneWidget);
  });

  testWidgets('answers a booking with the time that was asked for', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(
          type: NotificationType.bookingAccepted,
          params: {'businessName': 'Chez Awa', 'locationName': 'Hamdallaye', 'startsAt': '2026-10-20T18:30:00Z'},
        ),
      ];
    await _pump(tester, repository);

    expect(find.text('Table confirmée'), findsOneWidget);
    expect(find.textContaining('Chez Awa, '), findsOneWidget);
  });

  testWidgets('shows a notification of a type this version does not know without breaking', (tester) async {
    final repository = FakeNotificationsRepository()..items = [buildNotification(type: null, params: const {})];
    await _pump(tester, repository);

    expect(find.text('Notification'), findsOneWidget);
  });

  testWidgets('opening the screen marks everything as read', (tester) async {
    final repository = FakeNotificationsRepository();
    await _pump(tester, repository);

    expect(repository.markAllReadCalls, 1);
  });

  testWidgets('says so when there is nothing yet', (tester) async {
    final repository = FakeNotificationsRepository()..items = [];
    await _pump(tester, repository);

    expect(find.text('Aucune notification pour le moment'), findsOneWidget);
  });

  testWidgets('offers a retry when the list cannot be loaded', (tester) async {
    final repository = FakeNotificationsRepository()..error = const ApiException(kind: ApiErrorKind.domainRuleViolated);
    await _pump(tester, repository);

    expect(find.byType(ErrorRetryView), findsOneWidget);
  });
}
