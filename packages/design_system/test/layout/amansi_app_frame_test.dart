import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, {Widget Function(Widget child)? overlay}) => tester.pumpWidget(
    MaterialApp(
      builder: (_, child) => AmansiAppFrame(showsSplash: false, overlay: overlay, child: child),
      home: const Text('Accueil'),
    ),
  );

  testWidgets('the app is shown under the guard of the letters', (tester) async {
    await open(tester);

    expect(find.descendant(of: find.byType(AmansiTextScaleGuard), matching: find.text('Accueil')), findsOneWidget);
  });

  testWidgets('an app can put its own layer above every page', (tester) async {
    await open(tester, overlay: (child) => Stack(children: [child, const Text('Appel')]));

    expect(find.text('Accueil'), findsOneWidget);
    expect(find.descendant(of: find.byType(AmansiTextScaleGuard), matching: find.text('Appel')), findsOneWidget);
  });
}
