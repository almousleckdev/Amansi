import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(AmansiStatusTone tone) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: AmansiStatusPill(label: 'Open', tone: tone),
    ),
  ),
);

void main() {
  testWidgets('shows the label in the success color when positive', (tester) async {
    await tester.pumpWidget(_harness(AmansiStatusTone.positive));

    expect(find.text('Open'), findsOneWidget);
    expect(tester.widget<Text>(find.text('Open')).style?.color, AmansiColors.success);
  });

  testWidgets('shows the label in the danger color when negative', (tester) async {
    await tester.pumpWidget(_harness(AmansiStatusTone.negative));

    expect(tester.widget<Text>(find.text('Open')).style?.color, AmansiColors.danger);
  });

  testWidgets('shows the label in the primary color when neutral', (tester) async {
    await tester.pumpWidget(_harness(AmansiStatusTone.neutral));

    expect(tester.widget<Text>(find.text('Open')).style?.color, AmansiColors.primary);
  });

  testWidgets('shows the label in the warning color when it needs attention', (tester) async {
    await tester.pumpWidget(_harness(AmansiStatusTone.warning));

    expect(tester.widget<Text>(find.text('Open')).style?.color, AmansiColors.messageWarning);
  });
}
