import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the given icon and label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AmansiCategoryTile(icon: Icons.icecream_outlined, label: 'Desserts'),
        ),
      ),
    );

    expect(find.byIcon(Icons.icecream_outlined), findsOneWidget);
    expect(find.text('Desserts'), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiCategoryTile(
            icon: Icons.icecream_outlined,
            label: 'Desserts',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(AmansiCategoryTile));
    expect(tapped, isTrue);
  });
}
