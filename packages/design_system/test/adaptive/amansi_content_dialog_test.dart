import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(WidgetTester tester, TargetPlatform platform) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: platform),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showAmansiContentDialog(
              context: context,
              builder: (dialogContext) => Padding(
                padding: const EdgeInsets.all(24),
                child: AmansiTextButton(label: 'Close', onPressed: () => Navigator.of(dialogContext).pop()),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows a rounded Material dialog on Android', (tester) async {
    await _open(tester, TargetPlatform.android);

    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect((dialog.shape! as RoundedRectangleBorder).borderRadius, BorderRadius.circular(28));
    expect(find.text('Close'), findsOneWidget);
  });

  testWidgets('shows a rounded Cupertino surface on iOS, without a Material dialog', (tester) async {
    await _open(tester, TargetPlatform.iOS);

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Close'), findsOneWidget);
  });

  testWidgets('closes when its content asks to', (tester) async {
    await _open(tester, TargetPlatform.android);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Close'), findsNothing);
  });

  testWidgets('closes on iOS when tapping outside', (tester) async {
    await _open(tester, TargetPlatform.iOS);

    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();

    expect(find.text('Close'), findsNothing);
  });
}
