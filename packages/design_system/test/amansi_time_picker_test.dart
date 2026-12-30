import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TimeOfDay? chosen;

  Future<void> open(WidgetTester tester, TargetPlatform platform) async {
    chosen = null;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: platform),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => chosen = await showAmansiTimePicker(
              context: context,
              initialTime: const TimeOfDay(hour: 22, minute: 15),
              doneLabel: 'Valider',
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('an iPhone shows the wheels and keeps the hour', (tester) async {
    await open(tester, TargetPlatform.iOS);
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(chosen, const TimeOfDay(hour: 22, minute: 15));
  });

  testWidgets('an Android phone shows the clock', (tester) async {
    await open(tester, TargetPlatform.android);
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(chosen, const TimeOfDay(hour: 22, minute: 15));
  });
}
