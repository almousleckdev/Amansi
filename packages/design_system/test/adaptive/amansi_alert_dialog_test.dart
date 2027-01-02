import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  Future<List<bool>> ask(WidgetTester tester) async {
    final answers = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => AmansiButton(
            label: 'Ouvrir',
            onPressed: () async => answers.add(
              await showAmansiConfirmationDialog(
                context: context,
                title: 'Se déconnecter ?',
                content: 'Vous devrez vous reconnecter.',
                confirmText: 'Se déconnecter',
                cancelText: 'Annuler',
                isDestructive: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    return answers;
  }

  testWidgets('each phone shows its own dialog', (tester) async {
    await ask(tester);

    final onIos = defaultTargetPlatform == TargetPlatform.iOS;
    expect(find.byType(CupertinoAlertDialog), onIos ? findsOneWidget : findsNothing);
    expect(find.byType(AlertDialog), onIos ? findsNothing : findsOneWidget);
  }, variant: phones);

  testWidgets('a destructive answer is red', (tester) async {
    await ask(tester);

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final action = tester.widget<CupertinoDialogAction>(find.widgetWithText(CupertinoDialogAction, 'Se déconnecter'));
      expect(action.isDestructiveAction, isTrue);
    } else {
      final action = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Se déconnecter'));
      expect(action.style?.foregroundColor?.resolve({}), AmansiColors.danger);
    }
  }, variant: phones);

  for (final (label, expected) in [('Annuler', false), ('Se déconnecter', true)]) {
    testWidgets('answering $label gives $expected', (tester) async {
      final answers = await ask(tester);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(answers, [expected]);
    }, variant: phones);
  }
}
