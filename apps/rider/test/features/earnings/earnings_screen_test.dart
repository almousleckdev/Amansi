import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:rider_app/features/earnings/presentation/widgets/earnings_hero_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/earnings/data/earnings_period.dart';
import 'package:rider_app/core/widgets/refresh_button.dart';
import 'package:rider_app/features/earnings/data/earnings_summary_dto.dart';
import 'package:rider_app/features/earnings/data/transaction_page_dto.dart';
import 'package:rider_app/features/earnings/presentation/screens/earnings_screen.dart';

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
    await app.pump(tester, const EarningsScreen());
    await settle(tester);
  }

  testWidgets('shows today by default with the earnings, the deliveries and the balance', (tester) async {
    await open(tester);

    expect(app.earnings.calls, contains('summary:TODAY'));
    expect(find.text('Gains'), findsOneWidget);
    expect(find.text('Gains aujourd\'hui'), findsOneWidget);
    expect(find.text('3 livraisons'), findsOneWidget);
    expect(find.text('Solde disponible'), findsOneWidget);
    expect(find.text(frenchAmount(12350)), findsOneWidget);
    expect(find.text('Gains de livraison'), findsOneWidget);
    expect(find.text('Solde en attente'), findsOneWidget);
    expect(find.text(frenchAmount(3850)), findsOneWidget);
    expect(find.text('Retirer'), findsOneWidget);
  });

  testWidgets('shows the tips received in the period when there are some', (tester) async {
    app.earnings.summaryState = EarningsSummaryDto.fromJson(earningsSummaryJson(tips: 1500));
    await open(tester);

    expect(find.text('Pourboires ${frenchAmount(1500)}'), findsOneWidget);
  });

  testWidgets('hides the tips line when there are none', (tester) async {
    await open(tester);

    expect(find.textContaining('Pourboires'), findsNothing);
  });

  testWidgets('a tip in the history is shown as a credit with its order reference', (tester) async {
    app.earnings.transactionPages
      ..clear()
      ..add(
        TransactionPageDto.fromJson(
          transactionPageJson([transactionJson(kind: 'TIP', reference: 'AMS-TIP1', amount: 1500)]),
        ),
      );
    await open(tester);
    await tester.scrollUntilVisible(find.text('Pourboire · #AMS-TIP1'), 200);

    expect(find.text('Pourboire · #AMS-TIP1'), findsOneWidget);
    expect(find.text('+${frenchAmount(1500)}'), findsOneWidget);
  });

  testWidgets('the refresh button reloads the earnings', (tester) async {
    await open(tester);
    final before = app.earnings.calls.where((call) => call == 'summary:TODAY').length;

    await tester.tap(find.byType(RefreshButton));
    await settle(tester);

    expect(app.earnings.calls.where((call) => call == 'summary:TODAY').length, before + 1);
  });

  testWidgets('switching the period asks the server for that period', (tester) async {
    app.earnings.summaryByPeriod[EarningsPeriod.week] = EarningsSummaryDto.fromJson(
      earningsSummaryJson(deliveries: 1, earning: 1850),
    );
    await open(tester);

    await tester.tap(find.text('Cette semaine'));
    await settle(tester);

    expect(app.earnings.calls, contains('summary:WEEK'));
    expect(find.text('Gains cette semaine'), findsOneWidget);
    expect(find.text('1 livraison'), findsOneWidget);

    await tester.tap(find.text('Ce mois'));
    await settle(tester);
    expect(find.text('Gains ce mois'), findsOneWidget);
  });

  testWidgets('lists deliveries as credits and withdrawals as debits with their status', (tester) async {
    app.earnings.transactionPages[0] = TransactionPageDto.fromJson(
      transactionPageJson([
        transactionJson(),
        transactionJson(kind: 'WITHDRAWAL', reference: 'STRIPE_TEST', amount: 5000, status: 'REQUESTED'),
        transactionJson(kind: 'WITHDRAWAL', reference: 'STRIPE_TEST2', amount: 1000, status: 'REJECTED'),
        transactionJson(kind: 'WITHDRAWAL', reference: 'STRIPE_TEST3', amount: 2000, status: 'PAID'),
      ]),
    );
    await open(tester);

    expect(find.text('Historique des transactions'), findsOneWidget);
    expect(find.text('Livraison #AMS-4586EFGH'), findsOneWidget);
    expect(find.text('+${frenchAmount(2000)}'), findsOneWidget);
    expect(find.text('Retrait'), findsNWidgets(3));
    expect(find.text('−${frenchAmount(5000)}'), findsOneWidget);
    expect(find.text('En attente'), findsOneWidget);
    expect(find.text('Refusé'), findsOneWidget);
    expect(find.text('Payé'), findsOneWidget);
  });

  testWidgets('invites the driver to complete a first delivery when there is nothing yet', (tester) async {
    await open(tester);

    expect(find.text('Pas encore de gains.'), findsOneWidget);
    expect(find.text('Terminez votre première livraison pour commencer à gagner.'), findsOneWidget);
  });

  testWidgets('loads the next page of transactions on scroll', (tester) async {
    app.earnings.transactionPages
      ..clear()
      ..addAll([
        TransactionPageDto.fromJson(
          transactionPageJson(
            [for (var i = 0; i < 20; i++) transactionJson(reference: 'AMS-A$i')],
            size: 20,
            total: 25,
          ),
        ),
        TransactionPageDto.fromJson(
          transactionPageJson(
            [for (var i = 0; i < 5; i++) transactionJson(reference: 'AMS-B$i')],
            page: 1,
            size: 20,
            total: 25,
          ),
        ),
      ]);
    await open(tester);

    await tester.drag(find.byType(ListView), const Offset(0, -6000));
    await settle(tester);
    await settle(tester);

    expect(app.earnings.calls, contains('transactions:1'));
  });

  testWidgets('withdraw opens the withdrawal screen', (tester) async {
    await open(tester);

    await tester.tap(find.text('Retirer'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Retrait des gains'), findsOneWidget);
  });

  testWidgets('coming back from the withdrawal screen reads the balance and the history again', (tester) async {
    await open(tester);
    await tester.tap(find.text('Retirer'));
    await settle(tester);
    await settle(tester);
    app.earnings.calls.clear();

    await tester.tap(find.byType(AmansiBackButton).last);
    await settle(tester);
    await settle(tester);

    expect(app.earnings.calls, containsAll(['summary:TODAY', 'transactions:0']));
  });

  testWidgets('changing the period keeps the page on screen while the new amounts load', (tester) async {
    await open(tester);
    app.earnings.summaryLatency = const Duration(milliseconds: 300);

    await tester.tap(find.text('Cette semaine'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(AmansiTabBar), findsOneWidget);
    expect(find.text('Solde disponible'), findsOneWidget);
    expect(find.byType(EarningsHeroSkeleton), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    expect(find.byType(EarningsHeroSkeleton), findsNothing);
  });
}
