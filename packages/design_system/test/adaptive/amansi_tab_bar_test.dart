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
}
