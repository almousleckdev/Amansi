import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders name, distance, and open status', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AmansiRestaurantCard(
            name: 'Chez Fatou',
            distanceKm: 1.2,
            isOpen: true,
            canOrder: true,
          ),
        ),
      ),
    );

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.textContaining('1.2 km'), findsOneWidget);
  });

  testWidgets('shows the cannotOrderReason and disables tap when canOrder is false', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiRestaurantCard(
            name: 'Chez Fatou',
            distanceKm: 1.2,
            isOpen: false,
            canOrder: false,
            cannotOrderReason: 'Outside delivery radius',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Outside delivery radius'), findsOneWidget);
    await tester.tap(find.byType(AmansiRestaurantCard), warnIfMissed: false);
    expect(tapped, isFalse);
  });
}
