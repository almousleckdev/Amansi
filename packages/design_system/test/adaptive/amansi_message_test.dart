import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, {AmansiMessageTone tone = AmansiMessageTone.success}) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => showAmansiMessage(context, 'Saved', tone: tone),
          child: const Text('Go'),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('shows a Material snack bar on Android and no banner', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android));

    await tester.tap(find.text('Go'));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('shows a banner on iOS and never a snack bar', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    await tester.tap(find.text('Go'));
    await tester.pump();

    expect(find.text('Saved'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the iOS banner disappears on its own', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('the iOS banner does not block taps underneath', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => showAmansiMessage(context, 'Saved', tone: AmansiMessageTone.success),
                  child: const Text('Go'),
                ),
                TextButton(onPressed: () => taps++, child: const Text('Below')),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Go'));
    await tester.pump();
    await tester.tap(find.text('Below'));

    expect(taps, 1);
    await tester.pump(const Duration(seconds: 4));
  });

  const colours = {
    AmansiMessageTone.success: AmansiColors.messageSuccess,
    AmansiMessageTone.error: AmansiColors.messageError,
    AmansiMessageTone.warning: AmansiColors.messageWarning,
    AmansiMessageTone.info: AmansiColors.primary,
  };

  for (final MapEntry(key: tone, value: colour) in colours.entries) {
    testWidgets('a ${tone.name} message has its own colour and icon on Android', (tester) async {
      await tester.pumpWidget(_harness(TargetPlatform.android, tone: tone));

      await tester.tap(find.text('Go'));
      await tester.pump();

      expect(tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor, colour);
      expect(tester.widget<Text>(find.text('Saved')).style?.color, AmansiColors.surface);
      expect(find.byType(AmansiIcon), findsOneWidget);
    });

    testWidgets('a ${tone.name} message has the same colour on iOS', (tester) async {
      await tester.pumpWidget(_harness(TargetPlatform.iOS, tone: tone));

      await tester.tap(find.text('Go'));
      await tester.pump();

      final banner = tester.widget<DecoratedBox>(
        find.ancestor(of: find.text('Saved'), matching: find.byType(DecoratedBox)).first,
      );
      expect((banner.decoration as BoxDecoration).color, colour);
      expect(find.byType(AmansiIcon), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    test('the text of a ${tone.name} message is readable on its colour', () {
      final contrast = 1.05 / (colour.computeLuminance() + 0.05);

      expect(contrast, greaterThanOrEqualTo(4.5));
    });
  }

  testWidgets('a new message replaces the previous one on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    await tester.tap(find.text('Go'));
    await tester.pump();
    await tester.tap(find.text('Go'));
    await tester.pump();

    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a new message replaces the previous one on Android', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android));

    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 4100));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
  });
}
