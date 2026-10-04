import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: const Scaffold(body: AmansiImageTile(url: null, size: 56)),
    );

void main() {
  testWidgets('shows a Cupertino placeholder icon on iOS when there is no logo', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    expect(find.byIcon(CupertinoIcons.building_2_fill), findsOneWidget);
    expect(find.byIcon(Icons.storefront_outlined), findsNothing);
  });

  testWidgets('shows a Material placeholder icon on Android when there is no logo', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android));

    expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.building_2_fill), findsNothing);
  });

  testWidgets('falls back to the placeholder when the picture cannot be loaded', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: AmansiImageTile(url: 'https://img.test/broken.png', size: 56, placeholder: AmansiIcons.restaurant))),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
  });

  testWidgets('shows the given placeholder icon when there is no picture', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: AmansiImageTile(url: null, size: 56, placeholder: AmansiIcons.restaurant))),
    );

    expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
    expect(find.byIcon(Icons.storefront_outlined), findsNothing);
  });
}
