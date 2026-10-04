import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the given icon and label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AmansiCategoryTile(icon: AmansiIcons.dessert, label: 'Desserts'),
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
            icon: AmansiIcons.dessert,
            label: 'Desserts',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(AmansiCategoryTile));
    expect(tapped, isTrue);
  });

  testWidgets('shows a Cupertino icon on iOS and no ripple widget', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: const Scaffold(body: AmansiCategoryTile(icon: AmansiIcons.dessert, label: 'Desserts')),
      ),
    );

    expect(find.byIcon(CupertinoIcons.gift_fill), findsOneWidget);
    expect(find.byIcon(Icons.icecream_outlined), findsNothing);
    expect(find.byType(InkWell), findsNothing);
    expect(find.byType(CircleAvatar), findsNothing);
  });
}
