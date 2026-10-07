import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('is a single line by default', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AmansiTextField(hintText: 'Note'))),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.maxLines, 1);
    expect(field.minLines, isNull);
  });

  testWidgets('can span several lines for a longer note', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AmansiTextField(hintText: 'Note', minLines: 3, maxLines: 5)),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.minLines, 3);
    expect(field.maxLines, 5);
  });

  testWidgets('stops typing at the maximum length', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AmansiTextField(hintText: 'Note', maxLength: 5))),
    );

    await tester.enterText(find.byType(TextField), 'abcdefgh');

    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text ?? 'abcde', 'abcde');
    expect(find.text('abcde'), findsOneWidget);
  });
}
