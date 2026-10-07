import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness({required List<AmansiSwipeAction> actions, TextDirection direction = TextDirection.ltr}) => MaterialApp(
  home: Directionality(
    textDirection: direction,
    child: Scaffold(
      body: Center(
        child: SizedBox(
          width: 360,
          child: AmansiSwipeActionRow(
            actions: actions,
            child: Container(height: 80, color: AmansiColors.surface, alignment: Alignment.center, child: const Text('Order')),
          ),
        ),
      ),
    ),
  ),
);

List<AmansiSwipeAction> _actions(List<String> log) => [
  AmansiSwipeAction(label: 'Details', icon: AmansiIcons.info, color: AmansiColors.primary, onPressed: () => log.add('details')),
  AmansiSwipeAction(label: 'Delete', icon: AmansiIcons.delete, color: AmansiColors.danger, onPressed: () => log.add('delete')),
];

double _rowLeft(WidgetTester tester) => tester.getTopLeft(find.text('Order')).dx;

void main() {
  testWidgets('follows the finger while it is dragged to the left', (tester) async {
    await tester.pumpWidget(_harness(actions: _actions([])));
    final closedLeft = _rowLeft(tester);

    final gesture = await tester.startGesture(tester.getCenter(find.text('Order')));
    await gesture.moveBy(const Offset(-70, 0));
    await tester.pump();

    expect(_rowLeft(tester), lessThan(closedLeft));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('swiping left reveals both actions and a tap runs the chosen one then closes', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_harness(actions: _actions(log)));
    final closedLeft = _rowLeft(tester);

    await tester.drag(find.text('Order'), const Offset(-300, 0));
    await tester.pumpAndSettle();

    expect(_rowLeft(tester), closeTo(closedLeft - 144, 1));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(log, ['delete']);
    expect(_rowLeft(tester), closedLeft);
  });

  testWidgets('a short swipe snaps back and runs nothing', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_harness(actions: _actions(log)));
    final closedLeft = _rowLeft(tester);

    await tester.drag(find.text('Order'), const Offset(-30, 0));
    await tester.pumpAndSettle();

    expect(_rowLeft(tester), closedLeft);
    expect(log, isEmpty);
  });

  testWidgets('a quick fling opens it and tapping the content closes it again', (tester) async {
    await tester.pumpWidget(_harness(actions: _actions([])));
    final closedLeft = _rowLeft(tester);

    await tester.fling(find.text('Order'), const Offset(-60, 0), 1500);
    await tester.pumpAndSettle();
    expect(_rowLeft(tester), lessThan(closedLeft));

    await tester.tap(find.text('Order'));
    await tester.pumpAndSettle();
    expect(_rowLeft(tester), closedLeft);
  });

  testWidgets('swiping right never pulls the content past its resting place', (tester) async {
    await tester.pumpWidget(_harness(actions: _actions([])));
    final closedLeft = _rowLeft(tester);

    await tester.drag(find.text('Order'), const Offset(200, 0));
    await tester.pumpAndSettle();

    expect(_rowLeft(tester), closedLeft);
  });

  testWidgets('the actions are also offered to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    final log = <String>[];
    await tester.pumpWidget(_harness(actions: _actions(log)));

    final semantics = tester.getSemantics(find.byType(AmansiSwipeActionRow));
    expect(semantics.getSemanticsData().customSemanticsActionIds, isNotNull);
    handle.dispose();
  });
}
