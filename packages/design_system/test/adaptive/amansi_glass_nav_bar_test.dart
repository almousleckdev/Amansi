import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const items = [
    AmansiGlassNavItem(icon: Icons.home_outlined, label: 'Home'),
    AmansiGlassNavItem(icon: Icons.explore_outlined, label: 'Explore'),
  ];

  testWidgets('renders a CupertinoTabBar on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          bottomNavigationBar: AmansiGlassNavBar(currentIndex: 0, onTap: (_) {}, items: items),
        ),
      ),
    );

    expect(find.byType(CupertinoTabBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('renders a Material NavigationBar on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(
          bottomNavigationBar: AmansiGlassNavBar(currentIndex: 0, onTap: (_) {}, items: items),
        ),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(CupertinoTabBar), findsNothing);
  });

  testWidgets('reports the tapped index on Android', (tester) async {
    int? tappedIndex;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(
          bottomNavigationBar: AmansiGlassNavBar(
            currentIndex: 0,
            onTap: (index) => tappedIndex = index,
            items: items,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Explore'));
    expect(tappedIndex, 1);
  });
}
