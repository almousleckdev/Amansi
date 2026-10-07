import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/earnings/data/payout_account_dto.dart';
import 'package:rider_app/features/earnings/presentation/screens/payout_account_screen.dart';

import '../../support/dispatch_json.dart';
import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('shows the connected Stripe account and the test mode note', (tester) async {
    app.earnings.account = PayoutAccountDto.fromJson(payoutAccountJson());
    await app.pump(tester, const PayoutAccountScreen());
    await settle(tester);

    expect(find.text('Compte de paiement'), findsOneWidget);
    expect(find.text('Stripe'), findsOneWidget);
    expect(find.text('Connecté'), findsOneWidget);
    expect(find.text('Compte'), findsOneWidget);
    expect(find.text('moussa.diarra@email.com'), findsOneWidget);
    expect(find.text('Modifier'), findsOneWidget);
    expect(find.text('Mode test : aucun vrai paiement n\'est effectué.'), findsOneWidget);
  });

  testWidgets('without an account it offers to add one', (tester) async {
    await app.pump(tester, const PayoutAccountScreen());
    await settle(tester);

    expect(find.text('Aucun compte de paiement'), findsOneWidget);
    expect(find.text('Connecté'), findsNothing);
    expect(find.text('Ajouter un compte'), findsOneWidget);
  });

  testWidgets('adding an account saves it and shows it', (tester) async {
    await app.pump(tester, const PayoutAccountScreen());
    await settle(tester);

    await tester.tap(find.text('Ajouter un compte'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'nouveau@email.com');
    await tester.tap(find.text('Envoyez-moi un code'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).last, '4821');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await settle(tester);
    await settle(tester);

    expect(app.earnings.calls, contains('sendPayoutAccountCode'));
    expect(app.earnings.calls, contains('savePayoutAccount:nouveau@email.com:4821'));
    expect(find.text('nouveau@email.com'), findsOneWidget);
    expect(find.text('Connecté'), findsOneWidget);
  });
}
