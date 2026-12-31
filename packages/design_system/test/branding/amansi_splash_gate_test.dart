import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var taps = 0;

  setUp(() => taps = 0);

  Future<void> open(WidgetTester tester, {bool enabled = true, bool reducedMotion = false}) => tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
        child: AmansiSplashGate(enabled: enabled, child: child!),
      ),
      home: Center(
        child: GestureDetector(onTap: () => taps++, child: const Text('Accueil')),
      ),
    ),
  );

  double opacityOfLetter(WidgetTester tester, int index) => tester
      .widget<Opacity>(
        find.ancestor(of: find.byKey(AmansiSplash.letterKey(index)), matching: find.byType(Opacity)).first,
      )
      .opacity;

  testWidgets('the word is written letter by letter on the green of the brand', (tester) async {
    await open(tester);
    expect(opacityOfLetter(tester, 0), 0);

    await tester.pump(const Duration(milliseconds: 550));
    expect(opacityOfLetter(tester, 0), 1);
    expect(opacityOfLetter(tester, 3), inExclusiveRange(0, 1));
    expect(opacityOfLetter(tester, 6), 0);

    await tester.pump(const Duration(milliseconds: 750));
    expect([for (var i = 0; i < 7; i++) opacityOfLetter(tester, i)], everyElement(1));
    expect(
      [for (var i = 0; i < 7; i++) tester.widget<Text>(find.byKey(AmansiSplash.letterKey(i))).data].join(),
      'NADDINA',
    );
    final background = find.descendant(of: find.byType(AmansiSplash), matching: find.byType(ColoredBox)).first;
    expect(tester.widget<ColoredBox>(background).color, AmansiColors.primary);
  });

  testWidgets('the app loads behind it and takes no tap until it leaves', (tester) async {
    await open(tester);
    expect(find.text('Accueil'), findsOneWidget);
    await tester.tap(find.text('Accueil'), warnIfMissed: false);
    expect(taps, 0);

    await tester.pumpAndSettle();
    expect(find.byType(AmansiSplash), findsNothing);
    await tester.tap(find.text('Accueil'));
    expect(taps, 1);
  });

  testWidgets('someone who asked for less motion sees the whole word at once', (tester) async {
    await open(tester, reducedMotion: true);

    expect([for (var i = 0; i < 7; i++) opacityOfLetter(tester, i)], everyElement(1));
    await tester.pumpAndSettle();
    expect(find.byType(AmansiSplash), findsNothing);
  });

  testWidgets('it can be left out', (tester) async {
    await open(tester, enabled: false);

    expect(find.byType(AmansiSplash), findsNothing);
  });

  testWidgets('it fits a small phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(240, 400)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    await tester.pump(const Duration(milliseconds: 1300));

    expect(tester.getRect(find.byKey(AmansiSplash.letterKey(6))).right, lessThanOrEqualTo(240));
  });
}
