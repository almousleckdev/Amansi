import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/call_harness.dart';

void main() {
  late CallHarness harness;
  late FakeChatApi chat;
  late List<String> dialed;

  setUp(() {
    harness = CallHarness();
    chat = FakeChatApi()..detail = chatConversation(id: 'rider-chat', counterpartRole: ChatRole.rider);
    dialed = [];
  });

  Future<void> press(WidgetTester tester, {String? number = '+22370000042', String? orderId = 'order-1'}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...harness.overrides,
          chatApiProvider.overrideWithValue(chat),
          callSettingsProvider.overrideWithValue(() async {}),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => CallOverlay(child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => OrderCall.start(
                  context,
                  orderId: orderId,
                  counterpart: ChatRole.rider,
                  name: 'Moussa',
                  phoneNumber: number,
                  dial: (value) async => dialed.add(value),
                ),
                child: const Text('call'),
              ),
            ),
          ),
        ),
      ),
    );
    final container = ProviderScope.containerOf(tester.element(find.text('call')));
    await container.read(callAvailabilityProvider.notifier).refresh();
    await tester.tap(find.text('call'));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('the call is made in the app, in the chat of the order', (tester) async {
    await press(tester);
    expect(chat.calls, contains('open:order-1:RIDER'));
    expect(harness.api.requests, contains('start:rider-chat'));
    expect(find.byType(CallScreen), findsOneWidget);
    expect(dialed, isEmpty);
    await close(tester);
  });

  testWidgets('the phone never opens by itself while calls in the app are switched off', (tester) async {
    harness.api.available = false;
    await press(tester);
    expect(dialed, isEmpty);
    await tester.tap(find.text('Appeler'));
    await tester.pumpAndSettle();
    expect(dialed, ['+22370000042']);
    expect(chat.calls, isEmpty);
  });

  testWidgets('a hidden number is never dialed', (tester) async {
    harness.api.available = false;
    await press(tester, number: '7******2');
    expect(dialed, isEmpty);
    expect(find.text('Les appels sont indisponibles pour le moment.'), findsOneWidget);
  });

  testWidgets('an ordinary call is offered when the other app is too old', (tester) async {
    harness.api.fail('start', status: 409, code: 'CALL_NOT_SUPPORTED');
    await press(tester);
    expect(dialed, isEmpty);
    await tester.tap(find.text('Appeler'));
    await tester.pumpAndSettle();
    expect(dialed, ['+22370000042']);
  });

  testWidgets('with a hidden number the person is told to send a message', (tester) async {
    harness.api.fail('start', status: 409, code: 'CALL_NOT_SUPPORTED');
    await press(tester, number: '7******2');
    expect(find.text('Appeler'), findsNothing);
    expect(find.textContaining('Envoyez-lui un message'), findsOneWidget);
  });

  testWidgets('a person who refused the microphone can still make an ordinary call', (tester) async {
    harness.microphone.allowed = false;
    await press(tester);
    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appeler'));
    await tester.pumpAndSettle();
    expect(dialed, ['+22370000042']);
  });

  testWidgets('no ordinary call is offered to a person who opens the settings', (tester) async {
    harness.microphone.allowed = false;
    await press(tester);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('Appeler'), findsNothing);
    expect(dialed, isEmpty);
  });

  testWidgets('without internet an ordinary call is offered', (tester) async {
    chat.openFailure = const ChatApiException(status: ChatApiException.networkStatus, message: 'offline');
    await press(tester);
    expect(find.byType(CallScreen), findsNothing);
    await tester.tap(find.text('Appeler'));
    await tester.pumpAndSettle();
    expect(dialed, ['+22370000042']);
  });

  testWidgets('a finished order cannot be called about, not even by phone', (tester) async {
    chat.openFailure = const ChatApiException(status: 409, code: ChatApiException.endedCode, message: 'ended');
    await press(tester);
    expect(find.text('Appeler'), findsNothing);
    expect(find.text('L\'appel n\'est plus possible pour cette commande.'), findsOneWidget);
  });

  testWidgets('calls switched on since the app opened are made in the app', (tester) async {
    harness.api.available = false;
    await press(tester);
    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();
    harness.api.available = true;
    await tester.tap(find.text('call'));
    await tester.pumpAndSettle();
    expect(harness.api.requests, contains('start:rider-chat'));
    expect(dialed, isEmpty);
    await close(tester);
  });

  testWidgets('an order the server did not name is called by phone only once confirmed', (tester) async {
    await press(tester, orderId: null);
    expect(dialed, isEmpty);
    await tester.tap(find.text('Appeler'));
    await tester.pumpAndSettle();
    expect(dialed, ['+22370000042']);
  });
}
