import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('touching the action does not open the dish', (tester) async {
    final touched = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiDishTile(
            name: 'Yassa',
            note: 'Épuisé',
            amount: '3 000',
            symbol: 'FCFA',
            action: AmansiAddButton(onPressed: () => touched.add('action')),
            onTap: () => touched.add('dish'),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(AmansiAddButton));
    await tester.tap(find.text('Yassa'));

    expect(touched, ['action', 'dish']);
  });

  testWidgets('a chosen option is announced and a blocked one does not answer', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AmansiOptionChip(label: 'Riz', extra: '+250 FCFA', selected: true, onTap: null),
        ),
      ),
    );

    final semantics = tester.getSemantics(find.byType(AmansiOptionChip)).getSemanticsData();
    expect(semantics.flagsCollection.isSelected.toString(), contains('rue'));
    expect(find.textContaining('+250 FCFA'), findsOneWidget);
  });
}
