import 'package:amansi_design_system/amansi_design_system.dart';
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
}
