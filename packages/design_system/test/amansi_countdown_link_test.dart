import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _link({required VoidCallback? onPressed}) {
  return MaterialApp(
    home: Scaffold(
      body: AmansiCountdownLink(
        label: 'Resend code',
        duration: const Duration(seconds: 60),
        countdownLabelBuilder: (seconds) => 'Resend in ${seconds}s',
        onPressed: onPressed,
      ),
    ),
  );
}

void main() {
  testWidgets('shows the countdown and disables the link until it reaches zero', (tester) async {
    var presses = 0;
    await tester.pumpWidget(_link(onPressed: () => presses++));

    expect(find.text('Resend in 60s'), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    expect(presses, 0);

    await tester.pump(const Duration(seconds: 59));
    expect(find.text('Resend in 1s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Resend code'), findsOneWidget);
  });

  testWidgets('pressing the enabled link fires the callback and restarts the countdown', (tester) async {
    var presses = 0;
    await tester.pumpWidget(_link(onPressed: () => presses++));
    await tester.pump(const Duration(seconds: 60));

    await tester.tap(find.byType(TextButton));
    await tester.pump();

    expect(presses, 1);
    expect(find.text('Resend in 60s'), findsOneWidget);
  });

  testWidgets('a null callback keeps the link disabled after the countdown', (tester) async {
    await tester.pumpWidget(_link(onPressed: null));
    await tester.pump(const Duration(seconds: 60));

    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(button.onPressed, isNull);
  });
}
