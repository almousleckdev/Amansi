import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Android labels are readable against the dark glass background', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(
          bottomNavigationBar: AmansiGlassNavBar(
            currentIndex: 0,
            onTap: (_) {},
            items: const [
              AmansiGlassNavItem(icon: Icons.home_outlined, label: 'Home'),
              AmansiGlassNavItem(icon: Icons.explore_outlined, label: 'Explore'),
            ],
          ),
        ),
      ),
    );

    final theme = tester.widget<NavigationBarTheme>(find.byType(NavigationBarTheme));
    final labelStyle = theme.data.labelTextStyle!;

    expect(labelStyle.resolve({WidgetState.selected})!.color, Colors.white);
    expect(labelStyle.resolve({})!.color, Colors.white70);
  });
}
