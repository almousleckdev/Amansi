import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, VoidCallback onPressed) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(body: Center(child: AmansiChip(label: 'Burgers', onPressed: onPressed))),
    );

void main() {
  testWidgets('renders a Cupertino button on iOS and calls back', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_harness(TargetPlatform.iOS, () => taps++));

    expect(find.byType(CupertinoButton), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);

    await tester.tap(find.text('Burgers'));

    expect(taps, 1);
  });

  testWidgets('renders an ActionChip on Android and calls back', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_harness(TargetPlatform.android, () => taps++));

    expect(find.byType(ActionChip), findsOneWidget);
    expect(find.byType(CupertinoButton), findsNothing);

    await tester.tap(find.text('Burgers'));

    expect(taps, 1);
  });

  testWidgets('a selected chip is filled with the primary color on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(body: AmansiChip(label: 'Burgers', selected: true, onPressed: () {})),
      ),
    );

    expect(tester.widget<ActionChip>(find.byType(ActionChip)).backgroundColor, AmansiColors.primary);
  });

  testWidgets('a selected chip is filled with the primary color on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(body: AmansiChip(label: 'Burgers', selected: true, onPressed: () {})),
      ),
    );

    expect(tester.widget<CupertinoButton>(find.byType(CupertinoButton)).color, AmansiColors.primary);
  });

  testWidgets('an unselected chip stays muted', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, () {}));

    expect(tester.widget<ActionChip>(find.byType(ActionChip)).backgroundColor, AmansiColors.surfaceMuted);
  });

  testWidgets('a chip without a callback is disabled and muted on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: const Scaffold(body: AmansiChip(label: 'Full', onPressed: null)),
      ),
    );

    final chip = tester.widget<ActionChip>(find.byType(ActionChip));
    expect(chip.onPressed, isNull);
    expect(tester.widget<Text>(find.text('Full')).style?.color, AmansiColors.textMuted);
  });

  testWidgets('a chip without a callback is disabled and muted on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: const Scaffold(body: AmansiChip(label: 'Full', onPressed: null)),
      ),
    );

    final button = tester.widget<CupertinoButton>(find.byType(CupertinoButton));
    expect(button.onPressed, isNull);
    expect(tester.widget<Text>(find.text('Full')).style?.color, AmansiColors.textMuted);
  });
}
