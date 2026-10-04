import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(onPressed: () => showAmansiMessage(context, 'Saved'), child: const Text('Go')),
          ),
        ),
      ),
    );

void main() {
  testWidgets('shows a Material snack bar on Android and no banner', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android));

    await tester.tap(find.text('Go'));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('shows a banner on iOS and never a snack bar', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    await tester.tap(find.text('Go'));
    await tester.pump();

    expect(find.text('Saved'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the iOS banner disappears on its own', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('the iOS banner does not block taps underneath', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(onPressed: () => showAmansiMessage(context, 'Saved'), child: const Text('Go')),
                TextButton(onPressed: () => taps++, child: const Text('Below')),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Go'));
    await tester.pump();
    await tester.tap(find.text('Below'));

    expect(taps, 1);
    await tester.pump(const Duration(seconds: 4));
  });
}
