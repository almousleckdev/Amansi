import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late int asked;
  late bool answer;

  setUp(() {
    asked = 0;
    answer = false;
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AmansiSwipeToRemove(
          id: 'a',
          label: 'Retirer',
          onRemove: () async {
            asked++;
            return answer;
          },
          child: const SizedBox(height: 80, width: double.infinity, child: Text('Ramadan')),
        ),
      ),
    ),
  );

  for (final (side, offset) in [('left', const Offset(-600, 0)), ('right', const Offset(600, 0))]) {
    testWidgets('a swipe to the $side asks to remove and comes back when refused', (tester) async {
      await pump(tester);
      expect(find.text('Retirer'), findsNothing);

      await tester.drag(find.text('Ramadan'), offset);
      await tester.pumpAndSettle();

      expect(asked, 1);
      expect(find.text('Ramadan').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('it leaves once removed', (tester) async {
    answer = true;
    await pump(tester);

    await tester.drag(find.text('Ramadan'), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(asked, 1);
    expect(find.text('Ramadan').hitTestable(), findsNothing);
  });

  testWidgets('a short swipe does nothing', (tester) async {
    await pump(tester);

    await tester.drag(find.text('Ramadan'), const Offset(-60, 0));
    await tester.pumpAndSettle();

    expect(asked, 0);
  });
}
