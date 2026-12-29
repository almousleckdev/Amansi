import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child, {TargetPlatform platform = TargetPlatform.android}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(body: Center(child: child)),
        ),
      );

  group('unread number', () {
    for (final (count, label) in [(1, '1'), (6, '6'), (99, '99'), (100, '99+')]) {
      testWidgets('shows $label for $count', (tester) async {
        await pump(tester, AmansiBadged(count: count, child: const SizedBox.square(dimension: 40)));

        expect(find.text(label), findsOneWidget);
      });
    }

    testWidgets('shows nothing when everything is read', (tester) async {
      await pump(tester, const AmansiBadged(count: 0, child: SizedBox.square(dimension: 40)));

      expect(find.byType(AmansiCountBadge), findsNothing);
    });
  });

  group('notice tile', () {
    AmansiNoticeTile tile({required bool unread, VoidCallback? onTap}) => AmansiNoticeTile(
      icon: AmansiIcons.wallet,
      color: AmansiColors.success,
      title: 'Payment',
      body: 'Sent',
      time: '10:00',
      unread: unread,
      onTap: onTap ?? () {},
    );

    testWidgets('marks an unread notice and leaves a read one plain', (tester) async {
      await pump(tester, tile(unread: true));
      expect(find.byKey(AmansiNoticeTile.unreadKey), findsOneWidget);

      await pump(tester, tile(unread: false));
      expect(find.byKey(AmansiNoticeTile.unreadKey), findsNothing);
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('opens when tapped on $platform', (tester) async {
        var opened = 0;
        await pump(tester, tile(unread: true, onTap: () => opened++), platform: platform);

        await tester.tap(find.text('Payment'));

        expect(opened, 1);
      });
    }
  });

  testWidgets('notice details leave out the facts that are missing', (tester) async {
    await pump(
      tester,
      const AmansiNoticeDetails(
        icon: AmansiIcons.wallet,
        color: AmansiColors.success,
        title: 'Payment',
        body: 'Sent',
        facts: [('Date', '10:00'), ('Reason', null), ('Order', '')],
      ),
    );

    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Reason'), findsNothing);
    expect(find.text('Order'), findsNothing);
    expect(find.byType(AmansiButton), findsNothing);
  });
}
