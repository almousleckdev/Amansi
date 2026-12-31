import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const entries = [
    AmansiDayStripEntry(weekday: 'Jeu', day: '31', semanticLabel: 'jeudi 31 décembre'),
    AmansiDayStripEntry(weekday: 'Ven', day: '1', semanticLabel: 'vendredi 1 janvier', marked: true),
  ];

  testWidgets('a day is chosen, and only days with something carry a mark', (tester) async {
    final chosen = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Material(child: AmansiDayStrip(entries: entries, selectedIndex: 0, onSelected: chosen.add)),
      ),
    );
    await tester.tap(find.text('1'));

    expect(chosen, [1]);
    expect(find.byKey(AmansiDayStrip.markKey(0)), findsNothing);
    expect(find.byKey(AmansiDayStrip.markKey(1)), findsOneWidget);
    expect(find.bySemanticsLabel('vendredi 1 janvier'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));
}
