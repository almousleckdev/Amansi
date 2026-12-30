import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, double width) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        home: Row(
          children: [
            const Expanded(child: SizedBox()),
            AmansiRowTrailing(
              child: SizedBox(width: width, height: 10, key: const Key('end')),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('keeps the size of a short end and limits a long one', (tester) async {
    await show(tester, 80);
    expect(tester.getSize(find.byKey(const Key('end'))).width, 80);
    await show(tester, 400);
    expect(tester.getSize(find.byKey(const Key('end'))).width, 144);
  });
}
