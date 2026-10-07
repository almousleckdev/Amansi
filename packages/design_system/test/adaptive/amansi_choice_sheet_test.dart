import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, ValueChanged<String?> onResult) {
  return MaterialApp(
    theme: ThemeData(platform: platform),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: AmansiTextButton(
            label: 'open',
            onPressed: () async => onResult(
              await showAmansiChoiceSheet<String>(
                context: context,
                title: 'Language',
                cancelLabel: 'Cancel',
                choices: const [
                  AmansiChoice(value: 'fr', label: 'Français'),
                  AmansiChoice(value: 'en', label: 'English'),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'shows a Cupertino action sheet on iOS and returns the chosen value',
    (tester) async {
      String? result;
      await tester.pumpWidget(
        _harness(TargetPlatform.iOS, (value) => result = value),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoActionSheet), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      expect(find.text('Cancel'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(result, 'en');
    },
  );

  testWidgets(
    'shows a Material bottom sheet on Android and returns the chosen value',
    (tester) async {
      String? result;
      await tester.pumpWidget(
        _harness(TargetPlatform.android, (value) => result = value),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byType(ListTile), findsNWidgets(2));
      expect(find.byType(CupertinoActionSheet), findsNothing);

      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();

      expect(result, 'fr');
    },
  );

  testWidgets('returns null when the iOS sheet is cancelled', (tester) async {
    String? result = 'unset';
    await tester.pumpWidget(
      _harness(TargetPlatform.iOS, (value) => result = value),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
