import 'package:amansi_design_system/src/adaptive/amansi_choice_sheet.dart';
import 'package:amansi_design_system/src/adaptive/amansi_picker_row.dart';
import 'package:amansi_design_system/src/icons/amansi_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<int>> pump(WidgetTester tester, List<AmansiChoice<int>> choices, {int? selected}) async {
    final chosen = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiPickerRow<int>(
            icon: AmansiIcons.check,
            label: 'Visites',
            choices: choices,
            selected: selected,
            emptyLabel: 'Choisir',
            doneLabel: 'Valider',
            onChosen: chosen.add,
          ),
        ),
      ),
    );
    return chosen;
  }

  const choices = [AmansiChoice(value: 5, label: '5 visites'), AmansiChoice(value: 10, label: '10 visites')];

  testWidgets('shows the chosen label and reports another choice', (tester) async {
    final chosen = await pump(tester, choices, selected: 10);
    expect(find.text('10 visites'), findsOneWidget);

    await tester.tap(find.text('Visites'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 visites'));
    await tester.pumpAndSettle();
    expect(chosen, [5]);
  });

  testWidgets('invites to choose, and cannot open without choices', (tester) async {
    await pump(tester, const []);
    expect(find.text('Choisir'), findsOneWidget);
    await tester.tap(find.text('Visites'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
