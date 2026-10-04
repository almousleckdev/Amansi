import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(double fraction) => MaterialApp(
      home: Scaffold(body: SizedBox(width: 200, child: AmansiDistributionBar(fraction: fraction))),
    );

double _filledWidth(WidgetTester tester) =>
    tester.getSize(find.byKey(AmansiDistributionBar.fillKey)).width;

void main() {
  testWidgets('fills the given fraction of the track', (tester) async {
    await tester.pumpWidget(_harness(0.5));

    expect(_filledWidth(tester), 100);
  });

  testWidgets('an empty bar has no fill', (tester) async {
    await tester.pumpWidget(_harness(0));

    expect(_filledWidth(tester), 0);
  });

  testWidgets('a full bar fills the track', (tester) async {
    await tester.pumpWidget(_harness(1));

    expect(_filledWidth(tester), 200);
  });

  testWidgets('clamps fractions outside zero to one', (tester) async {
    await tester.pumpWidget(_harness(3));
    expect(_filledWidth(tester), 200);

    await tester.pumpWidget(_harness(-1));
    await tester.pump();
    expect(_filledWidth(tester), 0);
  });
}
