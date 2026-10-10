import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/widgets/grouped_row.dart';
import 'package:user_app/core/widgets/grouped_section.dart';

void main() {
  testWidgets('renders every row it is given', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GroupedSection(
            rows: [
              GroupedRow(label: 'Clear cache'),
              GroupedRow(label: 'Network diagnostics'),
              GroupedRow(label: 'Privacy management'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Clear cache'), findsOneWidget);
    expect(find.text('Network diagnostics'), findsOneWidget);
    expect(find.text('Privacy management'), findsOneWidget);
  });

  testWidgets('places a divider between rows but not after the last one', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GroupedSection(
            rows: [
              GroupedRow(label: 'First'),
              GroupedRow(label: 'Second'),
              GroupedRow(label: 'Third'),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(AmansiDivider), findsNWidgets(2));
  });

  testWidgets('renders no dividers for a single row', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GroupedSection(rows: [GroupedRow(label: 'Only row')]),
        ),
      ),
    );

    expect(find.byType(AmansiDivider), findsNothing);
  });
}
