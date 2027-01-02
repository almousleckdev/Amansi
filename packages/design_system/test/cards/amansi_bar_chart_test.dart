import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final selections = <int>[];

  Future<void> show(WidgetTester tester, List<num> values, {int? selected}) => tester.pumpWidget(
    MaterialApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          child: AmansiBarChart(
            values: values,
            selectedIndex: selected,
            semanticLabel: 'Ventes par jour',
            onSelected: selections.add,
          ),
        ),
      ),
    ),
  );

  setUp(selections.clear);

  double heightOf(WidgetTester tester, int index) => tester.getSize(find.byKey(AmansiBarChart.barKey(index))).height;

  testWidgets('bars follow their values, and an empty day keeps a thin line', (tester) async {
    await show(tester, [100, 50, 0]);

    expect(heightOf(tester, 0), AmansiBarChart.height);
    expect(heightOf(tester, 1), AmansiBarChart.height / 2);
    expect(heightOf(tester, 2), AmansiBarChart.emptyHeight);
  });

  testWidgets('a list of whole numbers draws like any other', (tester) async {
    final people = <int>[12, 62];
    await show(tester, people);
    expect(tester.takeException(), isNull);
    expect(heightOf(tester, 1), AmansiBarChart.height);
  });

  testWidgets('only zeros draw thin lines', (tester) async {
    await show(tester, [0, 0]);

    expect(heightOf(tester, 0), AmansiBarChart.emptyHeight);
  });

  testWidgets('touching anywhere above a day selects it, and sliding moves on', (tester) async {
    await show(tester, [100, 1, 50], selected: 0);
    await tester.tapAt(const Offset(150, 5));
    expect(selections, [1]);

    await tester.dragFrom(const Offset(150, 20), const Offset(130, 0));
    expect(selections.last, 2);
  });

  testWidgets('says what it shows', (tester) async {
    await show(tester, [1]);

    expect(find.bySemanticsLabel('Ventes par jour'), findsOneWidget);
  });
}
