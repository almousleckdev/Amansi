import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(Widget child, {TargetPlatform platform = TargetPlatform.android}) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: Center(child: child)));

void main() {
  group('AmansiFilterChip', () {
    testWidgets('shows its label and reacts to a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_harness(AmansiFilterChip(label: 'Open now', selected: false, onTap: () => taps++)));

      await tester.tap(find.text('Open now'));

      expect(taps, 1);
    });

    testWidgets('a selected chip is bold and framed in the primary color', (tester) async {
      await tester.pumpWidget(_harness(AmansiFilterChip(label: 'Open now', selected: true, onTap: () {})));

      final text = tester.widget<Text>(find.text('Open now'));
      expect(text.style?.fontWeight, FontWeight.w700);
      expect(text.style?.color, AmansiColors.primary);
      final decoration = tester.widget<Container>(find.byType(Container).first).decoration as BoxDecoration;
      expect((decoration.border as Border).top.color, AmansiColors.primary);
    });

    testWidgets('an unselected chip takes the background it is given', (tester) async {
      await tester.pumpWidget(
        _harness(AmansiFilterChip(label: 'Open now', selected: false, onTap: () {}, backgroundColor: AmansiColors.surfaceMuted)),
      );

      final decoration = tester.widget<Container>(find.byType(Container).first).decoration as BoxDecoration;
      expect(decoration.color, AmansiColors.surfaceMuted);
    });

    testWidgets('an unselected chip has no frame', (tester) async {
      await tester.pumpWidget(_harness(AmansiFilterChip(label: 'Open now', selected: false, onTap: () {})));

      final decoration = tester.widget<Container>(find.byType(Container).first).decoration as BoxDecoration;
      expect((decoration.border as Border).top.color, Colors.transparent);
    });
  });

  group('AmansiFloatingCartButton', () {
    testWidgets('shows a cart icon and the number of items', (tester) async {
      await tester.pumpWidget(_harness(AmansiFloatingCartButton(count: 3, onPressed: () {})));

      expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('shows no badge for an empty cart', (tester) async {
      await tester.pumpWidget(_harness(AmansiFloatingCartButton(count: 0, onPressed: () {})));

      expect(find.byKey(AmansiFloatingCartButton.badgeKey), findsNothing);
    });

    testWidgets('caps the badge at 99+', (tester) async {
      await tester.pumpWidget(_harness(AmansiFloatingCartButton(count: 150, onPressed: () {})));

      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped on Android', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_harness(AmansiFloatingCartButton(count: 1, onPressed: () => taps++)));

      await tester.tap(find.byIcon(Icons.shopping_cart_outlined));

      expect(taps, 1);
    });

    testWidgets('calls onPressed when tapped on iOS', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _harness(AmansiFloatingCartButton(count: 1, onPressed: () => taps++), platform: TargetPlatform.iOS),
      );

      await tester.tap(find.byIcon(CupertinoIcons.cart));

      expect(taps, 1);
    });

    testWidgets('uses a Cupertino cart on iOS', (tester) async {
      await tester.pumpWidget(_harness(AmansiFloatingCartButton(count: 1, onPressed: () {}), platform: TargetPlatform.iOS));

      expect(find.byIcon(CupertinoIcons.cart), findsOneWidget);
      expect(find.byIcon(Icons.shopping_cart_outlined), findsNothing);
      expect(find.byType(InkWell), findsNothing);
    });
  });

  group('AmansiPagedGrid', () {
    List<Widget> cells(int count) => [for (var i = 1; i <= count; i++) Text('c$i')];

    testWidgets('draws nothing without children', (tester) async {
      await tester.pumpWidget(_harness(const AmansiPagedGrid(children: [])));

      expect(find.byType(PageView), findsNothing);
    });

    testWidgets('ten cells fit one page with no dots', (tester) async {
      await tester.pumpWidget(_harness(AmansiPagedGrid(children: cells(10))));

      for (var i = 1; i <= 10; i++) {
        expect(find.text('c$i'), findsOneWidget);
      }
      expect(find.byKey(AmansiPagedGrid.dotsKey), findsNothing);
    });

    testWidgets('twelve cells make two pages with two dots, and the second page is reached by swiping', (tester) async {
      await tester.pumpWidget(_harness(AmansiPagedGrid(children: cells(12))));

      expect(find.byKey(AmansiPagedGrid.dotsKey), findsOneWidget);
      expect(find.descendant(of: find.byKey(AmansiPagedGrid.dotsKey), matching: find.byType(AnimatedContainer)), findsNWidgets(2));
      expect(find.text('c11'), findsNothing);

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('c11'), findsOneWidget);
      expect(find.text('c12'), findsOneWidget);
      expect(find.text('c1'), findsNothing);
    });

    testWidgets('a short list only takes the rows it needs', (tester) async {
      await tester.pumpWidget(_harness(AmansiPagedGrid(itemHeight: 90, children: cells(4))));

      expect(tester.getSize(find.byType(PageView)).height, 90);
    });

    testWidgets('the active dot is the long one', (tester) async {
      await tester.pumpWidget(_harness(AmansiPagedGrid(children: cells(12))));

      final widths = tester
          .widgetList<AnimatedContainer>(find.descendant(of: find.byKey(AmansiPagedGrid.dotsKey), matching: find.byType(AnimatedContainer)))
          .map((dot) => dot.constraints?.maxWidth)
          .toList();
      expect(widths, [20, 7]);
    });
  });

  group('AmansiSearchBar action', () {
    testWidgets('shows a Search button inside the bar and calls onAction', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_harness(AmansiSearchBar(hintText: 'Find', actionLabel: 'Search', onAction: () => taps++)));

      await tester.tap(find.byKey(AmansiSearchBar.actionKey));

      expect(find.text('Search'), findsOneWidget);
      expect(taps, 1);
    });

    testWidgets('has no button unless an action label is given', (tester) async {
      await tester.pumpWidget(_harness(const AmansiSearchBar(hintText: 'Find')));

      expect(find.byKey(AmansiSearchBar.actionKey), findsNothing);
    });

    testWidgets('can be framed in the primary color', (tester) async {
      await tester.pumpWidget(_harness(const AmansiSearchBar(hintText: 'Find', outlined: true)));

      final container = tester.widget<Container>(find.byType(Container).first);
      expect(((container.decoration as BoxDecoration).border as Border).top.color, AmansiColors.primary);
    });
  });
}
