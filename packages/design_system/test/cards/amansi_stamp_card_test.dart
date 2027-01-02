import 'package:amansi_design_system/src/adaptive/amansi_check_mark.dart';
import 'package:amansi_design_system/src/cards/amansi_stamp_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows one mark for each visit and ticks the visits already made', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AmansiStampCard(
            title: 'Chez Fatou',
            countLabel: '7 sur 10',
            stamps: 7,
            stampsNeeded: 10,
            goal: 'Encore 3 visites',
          ),
        ),
      ),
    );

    final marks = tester.widgetList<AmansiCheckMark>(find.byType(AmansiCheckMark));
    expect(marks, hasLength(10));
    expect(marks.where((mark) => mark.selected), hasLength(7));
    expect(find.text('7 sur 10'), findsOneWidget);
    expect(find.text('Encore 3 visites'), findsOneWidget);
  });
}
