import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: const Scaffold(appBar: AmansiAppBar(title: 'Chez Fatou')),
    );

void main() {
  testWidgets('renders a CupertinoNavigationBar on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    expect(find.byType(CupertinoNavigationBar), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('renders an AppBar on Android', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android));

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(CupertinoNavigationBar), findsNothing);
    expect(find.text('Chez Fatou'), findsOneWidget);
  });
}
