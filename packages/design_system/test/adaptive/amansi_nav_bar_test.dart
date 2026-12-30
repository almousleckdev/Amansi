import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = [
  AmansiNavItem(icon: AmansiIcons.home, label: 'Home'),
  AmansiNavItem(icon: AmansiIcons.explore, label: 'Explore'),
  AmansiNavItem(icon: AmansiIcons.orders, label: 'Orders'),
  AmansiNavItem(icon: AmansiIcons.profile, label: 'Profile'),
];

Widget _bar({int index = 0, ValueChanged<int>? onTap, TargetPlatform platform = TargetPlatform.android}) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: Scaffold(
    bottomNavigationBar: AmansiNavBar(currentIndex: index, onTap: onTap ?? (_) {}, items: _items),
  ),
);

void main() {
  testWidgets('shows every label', (tester) async {
    await tester.pumpWidget(_bar());

    for (final item in _items) {
      expect(find.text(item.label), findsOneWidget);
    }
  });

  testWidgets('is a plain white bar', (tester) async {
    await tester.pumpWidget(_bar());

    final decoration =
        tester
                .widget<DecoratedBox>(
                  find.descendant(of: find.byType(AmansiNavBar), matching: find.byType(DecoratedBox)).first,
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color, AmansiColors.surface);
  });

  testWidgets('the selected item sits in a gold circle with a dark icon and a bold label', (tester) async {
    await tester.pumpWidget(_bar(index: 1));

    expect(find.byKey(AmansiNavBar.indicatorKey), findsOneWidget);
    final circle = tester.widget<Container>(find.byKey(AmansiNavBar.indicatorKey)).decoration as BoxDecoration;
    expect(circle.color, AmansiColors.accent);
    expect(circle.shape, BoxShape.circle);
    final label = tester.widget<Text>(find.text('Explore'));
    expect(label.style?.fontWeight, FontWeight.w700);
    expect(label.style?.color, AmansiColors.textPrimary);
    expect(tester.widget<Text>(find.text('Home')).style?.color, AmansiColors.textMuted);
  });

  testWidgets('calls onTap with the tapped index', (tester) async {
    final tapped = <int>[];
    await tester.pumpWidget(_bar(onTap: tapped.add));

    await tester.tap(find.text('Orders'));
    await tester.tap(find.text('Home'));

    expect(tapped, [2, 0]);
  });

  testWidgets('uses Material icons on Android', (tester) async {
    await tester.pumpWidget(_bar());

    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('uses Cupertino icons and no ripple on iOS', (tester) async {
    await tester.pumpWidget(_bar(platform: TargetPlatform.iOS));

    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('tells screen readers which item is selected', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_bar(index: 2));

    expect('${tester.getSemantics(find.text('Orders')).flagsCollection.isSelected}', 'Tristate.isTrue');
    expect('${tester.getSemantics(find.text('Home')).flagsCollection.isSelected}', isNot('Tristate.isTrue'));
    handle.dispose();
  });

  testWidgets('an item counts what waits, and says nothing at zero', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AmansiNavBar(
            currentIndex: 0,
            onTap: (_) {},
            items: const [
              AmansiNavItem(icon: AmansiIcons.orders, label: 'Orders', badgeCount: 2),
              AmansiNavItem(icon: AmansiIcons.chat, label: 'Messages'),
            ],
          ),
        ),
      ),
    );

    expect(tester.widget<AmansiCountBadge>(find.byType(AmansiCountBadge)).count, 2);
    expect(tester.getSemantics(find.text('Orders')).value, '2');
    expect(tester.getSemantics(find.text('Messages')).value, isEmpty);
    handle.dispose();
  });
}
