import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, {double letters = 1}) => tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(letters)),
        child: const Scaffold(
          body: AmansiTotalRow(label: 'Total', amount: '12 500 FCFA'),
        ),
      ),
    ),
  );

  testWidgets('the amount ends at the edge of the page', (tester) async {
    await show(tester);
    final amount = tester.widget<Text>(find.text('12 500 FCFA'));

    expect(amount.textAlign, TextAlign.end);
    expect(tester.getTopRight(find.text('12 500 FCFA')).dx, tester.getTopRight(find.byType(AmansiTotalRow)).dx);
  });

  testWidgets('large letters wrap instead of overflowing', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await show(tester, letters: 2);

    expect(tester.takeException(), isNull);
  });
}
