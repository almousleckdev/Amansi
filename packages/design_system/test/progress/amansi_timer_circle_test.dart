import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness({double fraction = 0.5, Color color = AmansiColors.primarySoft}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: AmansiTimerCircle(fraction: fraction, label: '13:20', caption: 'reste', color: color),
    ),
  ),
);

void main() {
  testWidgets('shows the time and what it means', (tester) async {
    await tester.pumpWidget(_harness());

    expect(find.text('13:20'), findsOneWidget);
    expect(find.text('reste'), findsOneWidget);
  });

  testWidgets('the time takes the colour of the circle only when it is a warning', (tester) async {
    await tester.pumpWidget(_harness());
    expect(tester.widget<Text>(find.text('13:20')).style?.color, AmansiColors.textPrimary);

    await tester.pumpWidget(_harness(color: AmansiColors.danger));
    expect(tester.widget<Text>(find.text('13:20')).style?.color, AmansiColors.danger);
  });

  testWidgets('a long time stays inside the circle', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: AmansiTimerCircle(fraction: 1, label: '+1234', caption: 'min', color: AmansiColors.danger),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(AmansiTimerCircle)), const Size.square(AmansiTimerCircle.defaultSize));
  });

  test('the arc stays between nothing and the full circle', () {
    expect(
      const TimerCirclePainter(fraction: 1.4, color: AmansiColors.danger, trackColor: AmansiColors.shimmerBase).sweep,
      closeTo(6.2831, 0.001),
    );
    expect(
      const TimerCirclePainter(fraction: -1, color: AmansiColors.danger, trackColor: AmansiColors.shimmerBase).sweep,
      0,
    );
  });
}
