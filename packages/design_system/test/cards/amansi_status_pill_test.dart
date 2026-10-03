import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness({required bool positive}) => MaterialApp(
      home: Scaffold(body: Center(child: AmansiStatusPill(label: 'Open', positive: positive))),
    );

void main() {
  testWidgets('shows the label in the success color when positive', (tester) async {
    await tester.pumpWidget(_harness(positive: true));

    expect(find.text('Open'), findsOneWidget);
    expect(tester.widget<Text>(find.text('Open')).style?.color, AmansiColors.success);
  });

  testWidgets('shows the label in the danger color when not positive', (tester) async {
    await tester.pumpWidget(_harness(positive: false));

    expect(tester.widget<Text>(find.text('Open')).style?.color, AmansiColors.danger);
  });
}
