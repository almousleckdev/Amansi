import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the bell shows how many notifications are unread and opens them', (tester) async {
    var taps = 0;
    Future<void> show(int unread) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AmansiNotificationBell(unreadCount: unread, tooltip: 'Notifications', onPressed: () => taps++),
          ),
        ),
      ),
    );

    await show(3);
    expect(
      find.descendant(of: find.byKey(AmansiNotificationBell.defaultBadgeKey), matching: find.text('3')),
      findsOneWidget,
    );
    await tester.tap(find.byType(AmansiCircleButton));
    expect(taps, 1);

    await show(0);
    expect(find.byKey(AmansiNotificationBell.defaultBadgeKey), findsNothing);
  });
}
