import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows a title and up to four tiles on a row, each opening its feature', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiFeatureSection(
            title: 'My restaurant',
            tiles: [
              for (final label in ['Profile', 'Hours', 'Team', 'Places', 'Help'])
                AmansiFeatureTile(icon: AmansiIcons.time, label: label, onTap: () => opened.add(label)),
            ],
          ),
        ),
      ),
    );

    double top(String label) => tester.getTopLeft(find.text(label)).dy;
    expect(find.text('My restaurant'), findsOneWidget);
    expect(top('Places'), top('Profile'));
    expect(top('Help'), greaterThan(top('Profile')));

    await tester.tap(find.text('Team'));
    expect(opened, ['Team']);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('a tile counts what is waiting, and shows nothing when nothing is', (tester) async {
    Future<void> show(int count) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiFeatureTile(icon: AmansiIcons.calendar, label: 'Bookings', badgeCount: count, onTap: () {}),
        ),
      ),
    );
    await show(3);
    expect(find.text('3'), findsOneWidget);
    await show(0);
    expect(find.byType(AmansiCountBadge), findsNothing);
  });
}
