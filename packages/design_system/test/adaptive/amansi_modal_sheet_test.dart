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

  Widget styledHarness(TargetPlatform platform) => MaterialApp(
        theme: ThemeData(platform: platform),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAmansiModalSheet<void>(
                context: context,
                backgroundColor: const Color(0xFFF5F5F5),
                topRadius: 28,
                builder: (_) => const Text('Sheet content'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

  testWidgets('can have its own background and a larger top radius on Android', (tester) async {
    await tester.pumpWidget(styledHarness(TargetPlatform.android));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final sheet = tester.widget<BottomSheet>(find.byType(BottomSheet));
    expect(sheet.backgroundColor, const Color(0xFFF5F5F5));
    expect(
      (sheet.shape! as RoundedRectangleBorder).borderRadius,
      const BorderRadius.vertical(top: Radius.circular(28)),
    );
  });

  testWidgets('can have its own background on iOS', (tester) async {
    await tester.pumpWidget(styledHarness(TargetPlatform.iOS));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate((widget) => widget is ColoredBox && widget.color == const Color(0xFFF5F5F5)),
      findsOneWidget,
    );
  });
}
