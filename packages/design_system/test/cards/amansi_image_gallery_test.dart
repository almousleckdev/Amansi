import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> _urls(int count) => [for (var i = 1; i <= count; i++) 'https://img.test/$i.png'];

Future<void> _pump(WidgetTester tester, List<String> urls) => tester.pumpWidget(
      MaterialApp(home: Scaffold(body: Center(child: AmansiImageGallery(urls: urls, height: 200)))),
    );

void main() {
  testWidgets('draws nothing when there are no images', (tester) async {
    await _pump(tester, const []);

    expect(find.byKey(AmansiImageGallery.pageViewKey), findsNothing);
  });

  testWidgets('a single image has no counter and no dots', (tester) async {
    await _pump(tester, _urls(1));

    expect(find.byKey(AmansiImageGallery.pageViewKey), findsOneWidget);
    expect(find.byKey(AmansiImageGallery.dotsKey), findsNothing);
    expect(find.text('1/1'), findsNothing);
  });

  testWidgets('several images show a counter and one dot per image', (tester) async {
    await _pump(tester, _urls(6));

    expect(find.text('1/6'), findsOneWidget);
    expect(find.descendant(of: find.byKey(AmansiImageGallery.dotsKey), matching: find.byType(AnimatedContainer)), findsNWidgets(6));
  });

  testWidgets('swiping moves through every image to the last one', (tester) async {
    await _pump(tester, _urls(6));

    for (var page = 2; page <= 6; page++) {
      await tester.fling(find.byKey(AmansiImageGallery.pageViewKey), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('$page/6'), findsOneWidget);
    }
  });

  testWidgets('swiping back returns to the previous image', (tester) async {
    await _pump(tester, _urls(3));
    await tester.fling(find.byKey(AmansiImageGallery.pageViewKey), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();

    await tester.fling(find.byKey(AmansiImageGallery.pageViewKey), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('the active dot is wider than the others', (tester) async {
    await _pump(tester, _urls(3));

    final widths = tester
        .widgetList<AnimatedContainer>(find.descendant(of: find.byKey(AmansiImageGallery.dotsKey), matching: find.byType(AnimatedContainer)))
        .map((dot) => dot.constraints?.maxWidth)
        .toList();

    expect(widths, [16, 6, 6]);
  });

  testWidgets('can open on a chosen photo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiImageGallery(urls: const ['https://a/1.png', 'https://a/2.png', 'https://a/3.png'], initialPage: 2),
        ),
      ),
    );

    expect(find.text('3/3'), findsOneWidget);
  });

  testWidgets('peek mode narrows the viewport so neighbor pages show', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: AmansiImageGallery(urls: _urls(3), height: 200, peek: true))),
    );
    final pageView = tester.widget<PageView>(find.byKey(AmansiImageGallery.pageViewKey));
    expect(pageView.controller!.viewportFraction, AmansiImageGallery.peekViewportFraction);
  });

  testWidgets('peek has no effect with a single image, so it fills the width with no blank strips', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: AmansiImageGallery(urls: _urls(1), height: 200, peek: true))),
    );
    final pageView = tester.widget<PageView>(find.byKey(AmansiImageGallery.pageViewKey));
    expect(pageView.controller!.viewportFraction, 1.0);
  });

  testWidgets('peek defaults to off, unchanged for every existing caller', (tester) async {
    await _pump(tester, _urls(3));
    final pageView = tester.widget<PageView>(find.byKey(AmansiImageGallery.pageViewKey));
    expect(pageView.controller!.viewportFraction, 1.0);
  });

  testWidgets('an out of range start falls back to the nearest photo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiImageGallery(urls: const ['https://a/1.png', 'https://a/2.png'], initialPage: 9),
        ),
      ),
    );

    expect(find.text('2/2'), findsOneWidget);
  });
}
