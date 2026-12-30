import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, ValueChanged<int> onChanged, {int selected = 0}) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: Scaffold(
    body: AmansiTabBar(labels: const ['Menu', 'Reviews', 'Info'], selectedIndex: selected, onChanged: onChanged),
  ),
);

void main() {
  testWidgets('renders a Cupertino segmented control on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, (_) {}));

    expect(find.byType(CupertinoSlidingSegmentedControl<int>), findsOneWidget);
    expect(find.byKey(AmansiTabBar.underlineKey), findsNothing);
  });

  testWidgets('renders underlined text tabs on Android', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, (_) {}));

    expect(find.byType(CupertinoSlidingSegmentedControl<int>), findsNothing);
    expect(find.byKey(AmansiTabBar.underlineKey), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('shows every label on $platform', (tester) async {
      await tester.pumpWidget(_harness(platform, (_) {}));

      for (final label in ['Menu', 'Reviews', 'Info']) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('reports the tapped tab on $platform', (tester) async {
      int? changed;
      await tester.pumpWidget(_harness(platform, (index) => changed = index));

      await tester.tap(find.text('Info'));
      await tester.pump();

      expect(changed, 2);
    });
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('long labels fit on a narrow phone on $platform without overflowing', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(
            body: AmansiTabBar(
              labels: const ['Toutes les commandes', 'En cours', 'Remboursements'],
              selectedIndex: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Toutes les commandes'), findsOneWidget);
    });

    testWidgets('long labels wrap onto a second line instead of shrinking to fit on $platform', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(
            body: AmansiTabBar(
              labels: const ['Toutes les commandes', 'À évaluer', 'Remboursements'],
              selectedIndex: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      final label = tester.widget<Text>(find.text('Toutes les commandes'));
      expect(label.maxLines, 2);
      expect(label.softWrap, isNot(false));
    });
  }

  testWidgets('the selected tab can be marked with the accent colour', (tester) async {
    Widget bar(TargetPlatform platform) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: AmansiTabBar(
          labels: const ['Menu', 'Info'],
          selectedIndex: 0,
          selectedColor: AmansiColors.accent,
          onChanged: (_) {},
        ),
      ),
    );

    await tester.pumpWidget(bar(TargetPlatform.android));
    final tab = tester.widget<Container>(find.byKey(AmansiTabBar.underlineKey));
    expect(((tab.decoration! as BoxDecoration).border! as Border).bottom.color, AmansiColors.accent);

    await tester.pumpWidget(bar(TargetPlatform.iOS));
    await tester.pumpAndSettle();
    final control = tester.widget<CupertinoSlidingSegmentedControl<int>>(
      find.byType(CupertinoSlidingSegmentedControl<int>),
    );
    expect(control.thumbColor, AmansiColors.accent);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('a tab counts what waits on $platform', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(
            body: AmansiTabBar(
              labels: const ['New', 'Ready'],
              badgeCounts: const {0: 3, 1: 0},
              selectedIndex: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(tester.widget<AmansiCountBadge>(find.byType(AmansiCountBadge)).count, 3);
      expect(tester.takeException(), isNull);
    });
  }
}
