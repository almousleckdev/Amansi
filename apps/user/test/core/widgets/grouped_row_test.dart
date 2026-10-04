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
}
