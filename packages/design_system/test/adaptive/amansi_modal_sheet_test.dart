import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showAmansiModalSheet<void>(
                context: context,
                builder: (_) => const Text('Sheet content'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('opens a Cupertino popup on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Sheet content'), findsOneWidget);
    expect(find.byType(CupertinoPopupSurface), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('opens a Material bottom sheet on Android', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Sheet content'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(CupertinoPopupSurface), findsNothing);
  });

  testWidgets('returns the value the sheet pops with', (tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showAmansiModalSheet<String>(
                  context: context,
                  builder: (sheetContext) => TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop('done'),
                    child: const Text('Finish'),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(result, 'done');
  });
}
