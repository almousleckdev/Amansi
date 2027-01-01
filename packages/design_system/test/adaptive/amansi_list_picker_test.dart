import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  int? chosen;

  Future<void> open(WidgetTester tester, {int? selected}) async {
    chosen = null;
    await tester.pumpWidget(
      MaterialApp(
        theme: AmansiTheme.material(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => chosen = await showAmansiListPicker(
              context: context,
              title: 'Hour',
              choices: [for (var hour = 11; hour < 23; hour++) AmansiChoice(value: hour, label: '$hour:00')],
              selected: selected,
              doneLabel: 'Done',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('an iPhone turns a wheel and confirms', (tester) async {
    await open(tester, selected: 13);
    expect(find.byType(CupertinoPicker), findsOneWidget);
    final letters = tester.widget<RichText>(find.descendant(of: find.text('13:00'), matching: find.byType(RichText)));
    expect(letters.text.style?.color, AmansiColors.textPrimary);
    await tester.drag(find.byType(CupertinoPicker), const Offset(0, -40));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(chosen, 14);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Android shows a list and one tap chooses', (tester) async {
    await open(tester, selected: 12);
    expect(find.byType(CupertinoPicker), findsNothing);
    expect(tester.widget<ListTile>(find.widgetWithText(ListTile, '12:00')).selected, isTrue);
    await tester.tap(find.text('13:00'));
    await tester.pumpAndSettle();
    expect(chosen, 13);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('leaving without choosing changes nothing', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(chosen, isNull);
  }, variant: phones);
}
