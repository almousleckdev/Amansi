import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _first = DateTime(2026, 10, 4);
final _last = DateTime(2026, 12, 3);
final _initial = DateTime(2026, 10, 10);

Widget _harness(TargetPlatform platform, void Function(DateTime?) onResult) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                onResult(
                  await showAmansiDatePicker(
                    context: context,
                    initialDate: _initial,
                    firstDate: _first,
                    lastDate: _last,
                    doneLabel: 'Done',
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('opens a Cupertino date wheel on iOS and returns the date on Done', (tester) async {
    DateTime? picked;
    await tester.pumpWidget(_harness(TargetPlatform.iOS, (value) => picked = value));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(find.byType(DatePickerDialog), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(picked, _initial);
  });

  testWidgets('opens a Material date dialog on Android and returns the date on OK', (tester) async {
    DateTime? picked;
    await tester.pumpWidget(_harness(TargetPlatform.android, (value) => picked = value));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(find.byType(CupertinoDatePicker), findsNothing);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(picked, _initial);
  });

  testWidgets('returns nothing when the Material dialog is dismissed', (tester) async {
    DateTime? picked = DateTime(2000);
    await tester.pumpWidget(_harness(TargetPlatform.android, (value) => picked = value));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(picked, isNull);
  });

  testWidgets('returns nothing when the Cupertino sheet is dismissed', (tester) async {
    DateTime? picked = DateTime(2000);
    await tester.pumpWidget(_harness(TargetPlatform.iOS, (value) => picked = value));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(picked, isNull);
  });
}
