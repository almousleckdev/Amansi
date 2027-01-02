import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late FakeNotificationInbox<String> server;

  setUp(() {
    server = FakeNotificationInbox()
      ..items = [
        InboxNotification(id: 'n1', type: 'NEWS', params: const {}, createdAt: DateTime.utc(2027), read: false),
      ];
  });

  Future<void> open(WidgetTester tester, {bool sharedByTeam = false}) async {
    final list = InboxListController.provider<String>(
      inbox: Provider<NotificationInbox<String>>((_) => server),
      unreadCount: FutureProvider((_) => server.unreadCount()),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: InboxClearButton<String>(
              inbox: list,
              sharedByTeam: sharedByTeam,
              describeError: (_, _) => 'Pas de connexion',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapClear(WidgetTester tester) async {
    await tester.tap(find.byType(InboxClearButton<String>));
    await tester.pumpAndSettle();
  }

  testWidgets('the list is cleared only after a yes, then the button goes away', (tester) async {
    await open(tester);
    await tapClear(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.calls, isNot(contains('clear')));

    await tapClear(tester);
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(server.calls, contains('clear'));
    expect(tester.getSize(find.byType(InboxClearButton<String>)), Size.zero);
  }, variant: phones);

  testWidgets('a team is told that everyone loses the list', (tester) async {
    await open(tester, sharedByTeam: true);
    await tapClear(tester);

    expect(find.textContaining('your whole team'), findsOneWidget);
  });

  testWidgets('a failure is explained and keeps the list', (tester) async {
    await open(tester);
    await tapClear(tester);
    server.failure = const ApiException(kind: ApiErrorKind.network);
    await tester.tap(find.text('Clear all'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Pas de connexion'), findsOneWidget);
    expect(server.items, hasLength(1));
    await tester.pump(const Duration(seconds: 10));
  });
}
