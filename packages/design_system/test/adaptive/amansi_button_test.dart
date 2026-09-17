import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders a CupertinoButton on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: AmansiButton(label: 'Continue', onPressed: () {}),
      ),
    );

    expect(find.byType(CupertinoButton), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('renders an ElevatedButton on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(label: 'Continue', onPressed: () {}),
      ),
    );

    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(CupertinoButton), findsNothing);
  });

  testWidgets('renders the given label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(label: 'Place order', onPressed: () {}),
      ),
    );

    expect(find.text('Place order'), findsOneWidget);
  });
}
