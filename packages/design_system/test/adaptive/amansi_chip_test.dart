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
}
