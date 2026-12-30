import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/earnings/data/earnings_summary_dto.dart';
import 'package:rider_app/features/earnings/data/payout_account_dto.dart';
import 'package:rider_app/features/earnings/presentation/screens/withdrawal_screen.dart';

import '../../support/dispatch_json.dart';
import '../../support/rider_test_app.dart';
import '../../support/test_formats.dart';

void main() {
  late RiderTestApp app;

  setUp(() {
    app = RiderTestApp();
    app.earnings.account = PayoutAccountDto.fromJson(payoutAccountJson());
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await app.pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WithdrawalScreen())),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await settle(tester);
    await settle(tester);
  }

  testWidgets('shows the balance, the preset amounts, the minimum and who pays', (tester) async {
    await open(tester);

    expect(find.text('Retrait des gains'), findsOneWidget);
    expect(find.text('Solde disponible'), findsOneWidget);
    expect(find.text(frenchAmount(12350)), findsOneWidget);
    expect(find.text('Montant à retirer'), findsOneWidget);
    for (final preset in ['5 000', '10 000', '20 000']) {
      expect(find.text(preset.replaceAll(' ', ' ')), findsOneWidget);
    }
    expect(find.text('Montant minimum : ${frenchAmount(1000)}'), findsOneWidget);
    expect(find.text('Le paiement sera effectué via Stripe'), findsOneWidget);
  });

  testWidgets('the request stays disabled until a valid amount is chosen', (tester) async {
    await open(tester);

    final button = find.widgetWithText(AmansiButton, 'Demander un retrait');
    expect(tester.widget<AmansiButton>(button).onPressed, isNull);

    await tester.tap(find.text('10 000'));
    await tester.pump();

    expect(tester.widget<AmansiButton>(button).onPressed, isNotNull);
  });

  testWidgets('a preset above the balance cannot be chosen', (tester) async {
    await open(tester);

    await tester.tap(find.text('20 000'));
    await tester.pump();

    expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Demander un retrait')).onPressed, isNull);
  });

  testWidgets('requests the chosen preset and goes back with a confirmation', (tester) async {
    await open(tester);
    await tester.tap(find.text('10 000'));
    await tester.pump();

    await tester.tap(find.text('Demander un retrait'));
    await settle(tester);
    await settle(tester);

    expect(app.earnings.calls, contains('withdraw:10000'));
    expect(find.text('Demande de retrait envoyée.'), findsOneWidget);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a typed amount replaces the preset and is validated against the limits', (tester) async {
    await open(tester);
    await tester.tap(find.text('10 000'));
    await tester.pump();

    await tester.enterText(find.byType(EditableText), '500');
    await tester.pump();
    expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Demander un retrait')).onPressed, isNull);

    await tester.enterText(find.byType(EditableText), '12351');
    await tester.pump();
    expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Demander un retrait')).onPressed, isNull);

    await tester.enterText(find.byType(EditableText), '3000');
    await tester.pump();
    await tester.tap(find.text('Demander un retrait'));
    await settle(tester);
    expect(app.earnings.calls, contains('withdraw:3000'));
  });

  testWidgets('a server refusal is explained and the screen stays', (tester) async {
    await open(tester);
    await tester.tap(find.text('5 000'));
    await tester.pump();
    app.earnings.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'INSUFFICIENT_BALANCE');

    await tester.tap(find.text('Demander un retrait'));
    await settle(tester);

    expect(find.text('Le montant dépasse votre solde disponible.'), findsOneWidget);
    expect(find.text('Retrait des gains'), findsOneWidget);
  });

  testWidgets('a retry after a lost answer sends the same request id, a new visit sends another', (tester) async {
    await open(tester);
    await tester.tap(find.text('5 000'));
    await tester.pump();
    app.earnings.failNextWith = const ApiException(kind: ApiErrorKind.network);

    await tester.tap(find.text('Demander un retrait'));
    await settle(tester);
    await tester.tap(find.text('Demander un retrait'));
    await settle(tester);
    await settle(tester);

    await tester.tap(find.text('open'));
    await settle(tester);
    await settle(tester);
    await tester.tap(find.text('5 000'));
    await tester.pump();
    await tester.tap(find.text('Demander un retrait'));
    await settle(tester);

    final ids = app.earnings.withdrawalRequestIds;
    expect(ids, hasLength(3));
    expect(ids[1], ids[0]);
    expect(ids[2], isNot(ids[0]));
  });

  testWidgets('a request already recorded with another amount is explained and the screen closes', (tester) async {
    await open(tester);
    await tester.tap(find.text('5 000'));
    await tester.pump();
    app.earnings.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'REQUEST_ALREADY_USED');

    await tester.tap(find.text('Demander un retrait'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Votre première demande est déjà enregistrée. Vérifiez vos retraits.'), findsOneWidget);
    expect(find.text('Retrait des gains'), findsNothing);
  });

  testWidgets('without a payout account the button asks to add one first', (tester) async {
    app.earnings.account = null;
    app.earnings.summaryState = EarningsSummaryDto.fromJson(earningsSummaryJson());
    await open(tester);

    expect(find.text('Demander un retrait'), findsNothing);
    expect(find.text('Le paiement sera effectué via Stripe'), findsNothing);

    await tester.tap(find.text('Ajouter un compte'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Compte de paiement'), findsOneWidget);
  });
}
