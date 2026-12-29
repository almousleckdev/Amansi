import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a status screen shows the notice, its reason and the actions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AmansiStatusLayout(
          onRefresh: () async {},
          actions: [AmansiButton(label: 'Contact', onPressed: () {})],
          child: const AmansiStatusNotice(
            icon: AmansiIcons.blocked,
            color: AmansiColors.danger,
            title: 'Suspended',
            message: 'The account is suspended.',
            details: [AmansiReasonCard(title: 'Reason', reason: 'Hygiene')],
          ),
        ),
      ),
    );

    for (final text in ['Suspended', 'The account is suspended.', 'Reason', 'Hygiene', 'Contact']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('a failed screen offers one way forward', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiErrorRetry(message: 'No connection', actionLabel: 'Try again', onAction: () => retried++),
        ),
      ),
    );
    await tester.tap(find.text('Try again'));

    expect(find.text('No connection'), findsOneWidget);
    expect(retried, 1);
  });

  testWidgets('a login screen can start with the brand', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AmansiAuthLayout(header: AmansiElephantMark(height: 52), title: 'Title', children: []),
      ),
    );

    expect(tester.getTopLeft(find.byType(AmansiElephantMark)).dy, lessThan(tester.getTopLeft(find.text('Title')).dy));
    expect(tester.takeException(), isNull);
  });
}
