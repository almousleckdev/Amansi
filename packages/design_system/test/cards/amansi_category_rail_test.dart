import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the chosen entry on white and answers a tap on another one', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: AmansiCategoryRail.width,
            child: AmansiCategoryRail(
              entries: const [
                AmansiCategoryRailEntry(id: 'grill', label: 'Grillades'),
                AmansiCategoryRailEntry(id: 'drinks', label: 'Boissons', count: 2),
              ],
              selectedId: 'grill',
              onSelected: chosen.add,
            ),
          ),
        ),
      ),
    );

    expect(tester.widget<AmansiCategoryRailItem>(find.byType(AmansiCategoryRailItem).first).selected, isTrue);
    expect(tester.widget<AmansiCountBadge>(find.byType(AmansiCountBadge)).count, 2);
    await tester.tap(find.text('Boissons'));
    expect(chosen, ['drinks']);
  });
}
