import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/widgets/grouped_row.dart';

void main() {
  testWidgets('renders the label, value, and a chevron by default', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: GroupedRow(label: 'Email', value: 'me@example.com')),
      ),
    );

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('me@example.com'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('hides the chevron when showChevron is false', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: GroupedRow(label: 'Phone number', showChevron: false)),
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('renders a subtitle below the label when given', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GroupedRow(label: 'System permissions', subtitle: 'Manage app permissions'),
        ),
      ),
    );

    expect(find.text('System permissions'), findsOneWidget);
    expect(find.text('Manage app permissions'), findsOneWidget);
  });

  testWidgets('renders a trailing widget alongside the chevron', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GroupedRow(label: 'Notifications', trailing: Icon(Icons.notifications)),
        ),
      ),
    );

    expect(find.byIcon(Icons.notifications), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('calls onTap when the row is tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GroupedRow(label: 'Delete account', onTap: () => tapped = true)),
      ),
    );

    await tester.tap(find.text('Delete account'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('uses a Cupertino chevron and no ripple on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: const Scaffold(body: GroupedRow(label: 'Settings')),
      ),
    );

    expect(find.byIcon(CupertinoIcons.chevron_right), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('uses a Material chevron and a ripple on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: const Scaffold(body: GroupedRow(label: 'Settings')),
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    expect(find.byType(InkWell), findsOneWidget);
  });

  testWidgets('right-aligns values of different lengths and with or without a chevron on the same edge', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              GroupedRow(label: 'Name', value: 'Aïcha'),
              GroupedRow(label: 'Email', value: 'aicha.traore@example.com'),
              GroupedRow(label: 'Phone number', value: '+22370000000', showChevron: false),
            ],
          ),
        ),
      ),
    );

    final edges = [
      tester.getTopRight(find.text('Aïcha')).dx,
      tester.getTopRight(find.text('aicha.traore@example.com')).dx,
      tester.getTopRight(find.text('+22370000000')).dx,
    ];

    expect(edges[1], closeTo(edges[0], 0.5));
    expect(edges[2], closeTo(edges[0], 0.5));
  });

  testWidgets('keeps a short value next to the right edge instead of beside its label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: GroupedRow(label: 'Name', value: 'Aïcha', showChevron: false)),
      ),
    );

    final rowWidth = tester.getSize(find.byType(GroupedRow)).width;
    final valueRight = tester.getTopRight(find.text('Aïcha')).dx;

    expect(valueRight, greaterThan(rowWidth - 60));
  });
}
