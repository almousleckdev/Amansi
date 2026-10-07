import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the hint text and a leading search icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AmansiSearchBar(hintText: 'Search for a restaurant or dish')),
      ),
    );

    expect(find.text('Search for a restaurant or dish'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  testWidgets('calls onTap when read-only and tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiSearchBar(
            hintText: 'Search',
            readOnly: true,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('calls onChanged as the user types', (tester) async {
    String? typed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiSearchBar(hintText: 'Search', onChanged: (value) => typed = value),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'ACI 2000');

    expect(typed, 'ACI 2000');
  });

  testWidgets('does not accept text input when read-only', (tester) async {
    String? typed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiSearchBar(
            hintText: 'Search',
            readOnly: true,
            onChanged: (value) => typed = value,
          ),
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.readOnly, isTrue);
    expect(typed, isNull);
  });

  testWidgets('centres the icon and the hint on the same line inside a compact bar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: AmansiSearchBar(hintText: 'Search for a restaurant', actionLabel: 'Search')),
        ),
      ),
    );

    final bar = tester.getRect(find.byType(AmansiSearchBar));
    final icon = tester.getCenter(find.byIcon(Icons.search));
    final hint = tester.getCenter(find.text('Search for a restaurant'));

    expect(bar.height, AmansiSearchBar.height);
    expect(AmansiSearchBar.height, lessThan(38));
    expect((icon.dy - hint.dy).abs(), lessThan(1));
    expect((icon.dy - bar.center.dy).abs(), lessThan(1));
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('the icon, the hint and the bar share one centre line on $platform', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(
            body: Center(child: AmansiSearchBar(hintText: 'Search for a restaurant', actionLabel: 'Search')),
          ),
        ),
      );

      final bar = tester.getRect(find.byType(AmansiSearchBar));
      final icon = tester.getCenter(find.byIcon(platform == TargetPlatform.iOS ? CupertinoIcons.search : Icons.search));
      final hint = tester.getCenter(find.text('Search for a restaurant'));
      final action = tester.getCenter(find.text('Search'));

      expect((hint.dy - bar.center.dy).abs(), lessThan(1.5), reason: 'hint is off the centre of the bar');
      expect((icon.dy - bar.center.dy).abs(), lessThan(1.5), reason: 'icon is off the centre of the bar');
      expect((action.dy - bar.center.dy).abs(), lessThan(1.5), reason: 'action is off the centre of the bar');
    });
  }
}
