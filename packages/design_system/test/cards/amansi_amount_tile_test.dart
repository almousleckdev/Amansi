import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows what, when, how much and the state, and can be touched', (tester) async {
    var touched = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiAmountTile(
            icon: AmansiIcons.wallet,
            title: 'Commande 0001',
            details: const ['29 déc.', 'Réf. 12'],
            amount: '5 500 FCFA',
            status: 'Payé',
            statusColor: AmansiColors.success,
            onTap: () => touched++,
          ),
        ),
      ),
    );

    for (final text in ['Commande 0001', '29 déc.', 'Réf. 12', '5 500 FCFA', 'Payé']) {
      expect(find.text(text), findsOneWidget);
    }
    await tester.tap(find.text('Commande 0001'));
    expect(touched, 1);
  });
}
