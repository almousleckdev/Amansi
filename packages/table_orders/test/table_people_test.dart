import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/src/join_request_card.dart';
import 'package:amansi_table_orders/src/table_call.dart';
import 'package:amansi_table_orders/src/table_call_reason.dart';
import 'package:amansi_table_orders/src/table_people_card.dart';
import 'package:amansi_table_orders/src/table_person.dart';
import 'package:amansi_table_orders/src/testing/test_table_person.dart';
import 'package:amansi_table_orders/src/waiting_person.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/table_test_app.dart';

void main() {
  Map<String, dynamic> money(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};

  test('a person is read from the server', () {
    final person = TablePerson.fromJson({
      'id': 'p1',
      'name': 'Moussa',
      'avatarUrl': null,
      'me': false,
      'present': true,
      'dishes': 2,
      'dueInCash': money(6500),
      'paid': money(0),
      'canPay': true,
      'cashAskedAt': '2027-01-02T12:00:00Z',
    });

    expect(person.owes, isTrue);
    expect(person.waitsForCash, isTrue);
    expect(TablePerson.listFromJson(null), isEmpty);
  });

  test('a new call waits for the answer, then for the pause', () {
    final now = DateTime.utc(2027, 1, 2, 12);
    final open = TableCall.maybeFromJson({'id': 'c1', 'reason': 'OTHER', 'answeredAt': null, 'nextCallAt': null})!;
    final answered = TableCall(
      id: 'c1',
      reason: TableCallReason.question,
      answeredAt: now,
      nextCallAt: now.add(const Duration(minutes: 2)),
    );

    expect(open.blocksAnotherAt(now), isTrue);
    expect(answered.blocksAnotherAt(now.add(const Duration(minutes: 1))), isTrue);
    expect(answered.blocksAnotherAt(now.add(const Duration(minutes: 2))), isFalse);
    expect(TableCall.maybeFromJson(null), isNull);
  });

  testWidgets('everyone shows what they ordered and what they still owe', (tester) async {
    await tester.pumpWidget(
      tableTestApp(
        TablePeopleCard(
          people: [
            testTablePerson('Awa', me: true, dishes: 2, due: 9000),
            testTablePerson('Moussa', paid: 6500),
            testTablePerson('Fanta', paid: 2500, present: false),
          ],
        ),
      ),
    );

    expect(find.text('À cette table'), findsOneWidget);
    expect(find.text('Vous'), findsOneWidget);
    expect(find.text('2 plats'), findsOneWidget);
    expect(find.textContaining('000 FCFA'), findsOneWidget);
    expect(find.text('Payé'), findsNWidgets(2));
    expect(find.text('A quitté la table'), findsOneWidget);
  });

  testWidgets('a request is answered once', (tester) async {
    final answers = <bool>[];
    final sent = Completer<void>();
    await tester.pumpWidget(
      tableTestApp(
        JoinRequestCard(
          person: const WaitingPerson(requestId: 'r1', name: 'Moussa'),
          onAnswer: ({required accept}) {
            answers.add(accept);
            return sent.future;
          },
        ),
      ),
    );

    expect(find.text('Moussa veut rejoindre la table'), findsOneWidget);
    await tester.tap(find.text('Accepter'));
    await tester.pump();
    await tester.tap(find.text('Refuser'));
    sent.complete();
    await tester.pump();

    expect(answers, [true]);
  });

  testWidgets('large letters fit a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      tableTestApp(
        Column(
          children: [
            TablePeopleCard(
              people: [testTablePerson('Aboubacrine', due: 1250000, cashAskedAt: DateTime.utc(2027))],
              actionFor: (_) => AmansiTextButton(label: 'Quitter', onPressed: () {}),
            ),
            JoinRequestCard(
              person: const WaitingPerson(requestId: 'r1', name: 'Aboubacrine'),
              onAnswer: ({required accept}) async {},
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
