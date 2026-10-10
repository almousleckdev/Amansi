import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(WidgetTester tester, TargetPlatform platform, void Function(String?) onResult) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: platform),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => onResult(
            await showAmansiPasswordConfirmationDialog(
              context: context,
              title: 'Delete',
              content: 'Enter your password',
              passwordLabel: 'Password',
              confirmText: 'Confirm',
              cancelText: 'Cancel',
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('confirm stays disabled until a password is typed on $platform', (tester) async {
      String? result = 'unset';
      await _open(tester, platform, (value) => result = value);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your password'), findsOneWidget);
      expect(result, 'unset');

      await tester.enterText(find.byType(EditableText), 'Secret123!');
      await tester.pump();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(result, 'Secret123!');
    });

    testWidgets('cancel returns null on $platform', (tester) async {
      String? result = 'unset';
      await _open(tester, platform, (value) => result = value);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result, isNull);
    });
  }
}
