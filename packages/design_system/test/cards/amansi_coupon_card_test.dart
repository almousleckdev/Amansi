import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget card) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: SizedBox(width: 320, child: card)),
  ),
);

Color? _amountColor(WidgetTester tester) => tester.widget<Text>(find.text('1 000')).style?.color;

void main() {
  testWidgets('a usable coupon shows its amount in yellow and can be picked', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      AmansiCouponCard(
        value: '1 000',
        unit: 'FCFA',
        title: 'Bienvenue',
        detail: 'Dès 5 000 FCFA',
        footer: 'Encore 6 jours',
        tag: 'Expire bientôt',
        onTap: () => taps++,
      ),
    );

    await tester.tap(find.byType(AmansiCouponCard));
    expect(taps, 1);
    expect(_amountColor(tester), AmansiColors.accent);
    expect(find.byType(AmansiTag), findsOneWidget);
  });

  testWidgets('a used coupon is grey', (tester) async {
    await _pump(tester, const AmansiCouponCard(value: '1 000', title: 'Bienvenue', footer: 'Utilisé', muted: true));

    expect(_amountColor(tester), AmansiColors.textMuted);
  });
}
