import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/core/widgets/refresh_button.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/data/history_outcome.dart';
import 'package:rider_app/features/dispatch/data/history_page_dto.dart';
import 'package:rider_app/features/orders/presentation/screens/orders_screen.dart';

import '../../support/dispatch_json.dart';
import '../../support/rider_test_app.dart';
import '../../support/test_formats.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await app.pump(tester, const OrdersScreen());
    await settle(tester);
  }

  testWidgets('shows the title and the three tabs', (tester) async {
    await open(tester);

    expect(find.text('Commandes'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Terminées'), findsOneWidget);
    expect(find.text('Annulées'), findsOneWidget);
  });

  testWidgets('the refresh button reloads the delivery in progress', (tester) async {
    await open(tester);
    final before = app.repository.calls.where((call) => call == 'currentDelivery').length;

    await tester.tap(find.byType(RefreshButton));
    await settle(tester);

    expect(app.repository.calls.where((call) => call == 'currentDelivery').length, before + 1);
  });

  group('active', () {
    testWidgets('invites the driver to stay online when nothing is in progress', (tester) async {
      await open(tester);

      expect(find.text('Aucune livraison en cours.'), findsOneWidget);
      expect(find.text('Restez en ligne pour recevoir de nouvelles livraisons.'), findsOneWidget);
    });

    testWidgets('shows the delivery in progress as a card and opens it', (tester) async {
      app.repository.delivery = DeliveryDto.fromJson(deliveryJson());
      await open(tester);

      expect(find.text('#AMS-4587ABCD'), findsOneWidget);
      expect(find.text('En cours'), findsOneWidget);
      expect(find.text('Le Jardin – Restaurant'), findsOneWidget);
      expect(find.text('4,8 km • 18 min'), findsOneWidget);
      expect(find.text(frenchAmount(1850)), findsOneWidget);

      await tester.tap(find.text('#AMS-4587ABCD'));
      await settle(tester);
      await settle(tester);

      expect(find.text('Livraison en cours'), findsOneWidget);
    });
  });

  group('completed', () {
    testWidgets('lists the delivered deliveries with their status, leg, earning and time', (tester) async {
      app.repository.historyPages[HistoryOutcome.delivered] = [
        HistoryPageDto.fromJson(historyPageJson([historyEntryJson()])),
      ];
      await open(tester);

      await tester.tap(find.text('Terminées'));
      await settle(tester);

      expect(app.repository.calls, contains('history:DELIVERED:0'));
      expect(find.text('#AMS-4586EFGH'), findsOneWidget);
      expect(find.text('Livré'), findsOneWidget);
      expect(find.text('Chez Fatou – Café'), findsOneWidget);
      expect(find.text('3,2 km • 15 min'), findsOneWidget);
      expect(find.text(frenchAmount(1850)), findsOneWidget);
    });

    testWidgets('says so when there is nothing yet', (tester) async {
      await open(tester);

      await tester.tap(find.text('Terminées'));
      await settle(tester);

      expect(find.text('Aucune livraison terminée pour le moment.'), findsOneWidget);
    });

    testWidgets('loads the next page when the driver scrolls down', (tester) async {
      app.repository.historyPages[HistoryOutcome.delivered] = [
        HistoryPageDto.fromJson(
          historyPageJson([for (var i = 0; i < 20; i++) historyEntryJson(reference: 'AMS-A$i')], size: 20, total: 25),
        ),
        HistoryPageDto.fromJson(
          historyPageJson(
            [for (var i = 0; i < 5; i++) historyEntryJson(reference: 'AMS-B$i')],
            page: 1,
            size: 20,
            total: 25,
          ),
        ),
      ];
      await open(tester);
      await tester.tap(find.text('Terminées'));
      await settle(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -6000));
      await settle(tester);
      await settle(tester);

      expect(app.repository.calls, contains('history:DELIVERED:1'));
    });

    testWidgets('does not ask for more when everything is loaded', (tester) async {
      app.repository.historyPages[HistoryOutcome.delivered] = [
        HistoryPageDto.fromJson(historyPageJson([for (var i = 0; i < 3; i++) historyEntryJson(reference: 'AMS-C$i')])),
      ];
      await open(tester);
      await tester.tap(find.text('Terminées'));
      await settle(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await settle(tester);

      expect(app.repository.calls.where((call) => call == 'history:DELIVERED:1'), isEmpty);
    });

    testWidgets('a failure to load can be retried', (tester) async {
      await open(tester);
      app.repository.failNextWith = const ApiException(kind: ApiErrorKind.network);

      await tester.tap(find.text('Terminées'));
      await settle(tester);
      expect(find.text('Réessayer'), findsOneWidget);

      await tester.tap(find.text('Réessayer'));
      await settle(tester);

      expect(find.text('Aucune livraison terminée pour le moment.'), findsOneWidget);
    });
  });

  group('cancelled', () {
    testWidgets('lists the deliveries the driver gave up as cancelled', (tester) async {
      app.repository.historyPages[HistoryOutcome.released] = [
        HistoryPageDto.fromJson(historyPageJson([historyEntryJson(outcome: 'RELEASED', reason: 'Crevaison')])),
      ];
      await open(tester);

      await tester.tap(find.text('Annulées'));
      await settle(tester);

      expect(app.repository.calls, contains('history:RELEASED:0'));
      expect(find.text('Annulé'), findsOneWidget);
    });

    testWidgets('says so when there is nothing', (tester) async {
      await open(tester);

      await tester.tap(find.text('Annulées'));
      await settle(tester);

      expect(find.text('Aucune livraison annulée.'), findsOneWidget);
    });
  });

  testWidgets('is available in English', (tester) async {
    final english = RiderTestApp(locale: const Locale('en'));
    await english.pump(tester, const OrdersScreen());
    await settle(tester);

    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('No delivery in progress.'), findsOneWidget);
  });

  group('swiping a delivery to the left', () {
    Future<void> swipeLeft(WidgetTester tester, String reference) async {
      await tester.drag(find.text(reference), const Offset(-400, 0));
      await settle(tester);
      await settle(tester);
    }

    Future<void> openCompleted(WidgetTester tester, List<String> references) async {
      app.repository.historyPages[HistoryOutcome.delivered] = [
        HistoryPageDto.fromJson(
          historyPageJson([for (final reference in references) historyEntryJson(reference: reference)]),
        ),
      ];
      await open(tester);
      await tester.tap(find.text('Terminées'));
      await settle(tester);
    }

    testWidgets('a finished delivery offers details and delete', (tester) async {
      await openCompleted(tester, ['AMS-A1']);

      await swipeLeft(tester, '#AMS-A1');

      expect(find.text('Détails'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);
    });

    testWidgets('the details action shows the whole delivery', (tester) async {
      await openCompleted(tester, ['AMS-A1']);

      await swipeLeft(tester, '#AMS-A1');
      await tester.tap(find.text('Détails'));
      await settle(tester);
      await settle(tester);

      expect(find.text('Détails de la livraison'), findsOneWidget);
      expect(find.text('Chez Fatou – Café'), findsWidgets);
      expect(find.text('blue gate'), findsOneWidget);
      expect(find.text('Votre gain'), findsOneWidget);
    });

    testWidgets('deleting asks first and then removes only that delivery', (tester) async {
      await openCompleted(tester, ['AMS-A1', 'AMS-A2']);

      await swipeLeft(tester, '#AMS-A1');
      await tester.tap(find.text('Supprimer').first);
      await settle(tester);
      await settle(tester);
      expect(find.text('Retirer cette livraison ?'), findsOneWidget);
      expect(app.repository.calls.where((call) => call.startsWith('removeFromHistory')), isEmpty);

      await tester.tap(find.text('Retirer'));
      await settle(tester);
      await settle(tester);

      expect(app.repository.calls, contains('removeFromHistory:delivery-AMS-A1'));
      expect(find.text('#AMS-A1'), findsNothing);
      expect(find.text('#AMS-A2'), findsOneWidget);
      expect(find.text('Livraison retirée'), findsOneWidget);
    });

    testWidgets('cancelling the question keeps the delivery', (tester) async {
      await openCompleted(tester, ['AMS-A1']);

      await swipeLeft(tester, '#AMS-A1');
      await tester.tap(find.text('Supprimer'));
      await settle(tester);
      await settle(tester);
      await tester.tap(find.text('Annuler'));
      await settle(tester);

      expect(app.repository.calls.where((call) => call.startsWith('removeFromHistory')), isEmpty);
      expect(find.text('#AMS-A1'), findsOneWidget);
    });

    testWidgets('a cancelled delivery can be removed too', (tester) async {
      app.repository.historyPages[HistoryOutcome.released] = [
        HistoryPageDto.fromJson(historyPageJson([historyEntryJson(outcome: 'RELEASED', reason: 'Crevaison')])),
      ];
      await open(tester);
      await tester.tap(find.text('Annulées'));
      await settle(tester);

      await swipeLeft(tester, '#AMS-4586EFGH');

      expect(find.text('Détails'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);
    });

    testWidgets('the delivery in progress can only show its details, never be deleted', (tester) async {
      app.repository.delivery = DeliveryDto.fromJson(deliveryJson());
      await open(tester);

      await swipeLeft(tester, '#AMS-4587ABCD');

      expect(find.text('Détails'), findsOneWidget);
      expect(find.text('Supprimer'), findsNothing);
    });
  });
}
