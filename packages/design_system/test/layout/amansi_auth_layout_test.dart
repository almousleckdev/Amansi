import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({required bool fullscreen}) => MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              fullscreenDialog: fullscreen,
              builder: (_) => const AmansiAuthLayout(
                title: 'Title',
                description: 'Description',
                footer: Text('Footer'),
                children: [Text('Form')],
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );

void main() {
  for (final (fullscreen, tooltip) in [(true, 'Close'), (false, 'Back')]) {
    testWidgets('the $tooltip button leaves the screen', (tester) async {
      await tester.pumpWidget(_host(fullscreen: fullscreen));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);

      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();

      expect(find.text('Title'), findsNothing);
    });
  }

  testWidgets('the first screen of the app offers nothing to leave', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AmansiAuthLayout(title: 'Title', children: [])));

    expect(find.byType(AmansiIconButton), findsNothing);
  });

  testWidgets('the form scrolls instead of overflowing on a small screen with the keyboard open', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: AmansiAuthLayout(
          title: 'Title',
          footer: SizedBox(height: 160),
          children: [SizedBox(height: 300)],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
