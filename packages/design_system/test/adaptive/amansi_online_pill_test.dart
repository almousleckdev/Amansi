import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, {required bool online, VoidCallback? onPressed}) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: AmansiOnlinePill(online: online, label: 'State', onPressed: onPressed),
        ),
      ),
    ),
  );

  testWidgets('is green online and grey offline', (tester) async {
    await show(tester, online: true);
    expect(tester.widget<Text>(find.text('State')).style!.color, AmansiColors.success);
    await show(tester, online: false);
    expect(tester.widget<Text>(find.text('State')).style!.color, AmansiColors.textMuted);
  });

  testWidgets('answers a tap', (tester) async {
    var taps = 0;
    await show(tester, online: true, onPressed: () => taps++);
    await tester.tap(find.text('State'));
    expect(taps, 1);
  });
}
