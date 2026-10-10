import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, int value) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(body: Center(child: AmansiStarRating(value: value))),
    );

void main() {
  testWidgets('shows five Cupertino stars on iOS with the rated ones filled', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, 3));

    expect(find.byIcon(Icons.star), findsNWidgets(3));
    expect(find.byIcon(Icons.star_border), findsNWidgets(2));
  });

  testWidgets('shows five Material stars on Android with the rated ones filled', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, 4));

    expect(find.byIcon(Icons.star), findsNWidgets(4));
    expect(find.byIcon(Icons.star_border), findsNWidgets(1));
  });

  testWidgets('five stars fill every star and zero fills none', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, 5));
    expect(find.byIcon(Icons.star), findsNWidgets(5));

    await tester.pumpWidget(_harness(TargetPlatform.android, 0));
    await tester.pump();
    expect(find.byIcon(Icons.star_border), findsNWidgets(5));
  });

  testWidgets('describes itself to screen readers', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, 4));

    expect(find.bySemanticsLabel('4 / 5'), findsOneWidget);
  });

  testWidgets('can show a single star', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AmansiStarRating(value: 1, starCount: 1))),
    );

    expect(find.byIcon(Icons.star), findsOneWidget);
  });
}
