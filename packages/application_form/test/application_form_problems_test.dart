import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final name = TextEditingController();
  var sent = 0;

  setUp(() {
    name.clear();
    sent = 0;
  });

  Widget form({TargetPlatform platform = TargetPlatform.android}) {
    var pointedOut = false;
    return MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ListenableBuilder(
            listenable: name,
            builder: (context, _) => ApplicationFormLayout(
              submitLabel: 'Continue',
              complete: name.text.isNotEmpty,
              onIncomplete: () => setState(() => pointedOut = true),
              onSubmit: () => sent++,
              children: [
                ApplicationSection(
                  title: 'Details',
                  children: [
                    ApplicationTextField(
                      controller: name,
                      hint: 'Name',
                      error: pointedOut && name.text.isEmpty ? 'Required' : null,
                    ),
                  ],
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> pressContinue(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(AmansiButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AmansiButton));
    await tester.pumpAndSettle();
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('an incomplete form is not sent and scrolls to the first problem on $platform', (tester) async {
      await tester.pumpWidget(form(platform: platform));
      expect(find.text('Required'), findsNothing);

      await pressContinue(tester);

      expect(sent, 0);
      expect(find.text('Required').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('a folded section opens again to show its problem', (tester) async {
    await tester.pumpWidget(form());
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);

    await pressContinue(tester);
    expect(find.text('Required').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNothing);
  });

  testWidgets('the problem goes away once corrected, and the form is sent', (tester) async {
    await tester.pumpWidget(form());
    await pressContinue(tester);

    await tester.enterText(find.byType(TextField), 'Awa');
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNothing);

    await pressContinue(tester);
    expect(sent, 1);
  });

  test('a name has at least two letters and no figures', () {
    for (final name in ['Awa', "N'Diaye", 'Traoré', 'Jean-Marc', 'Bâ']) {
      expect(ApplicationFieldChecks.isPersonName(name), isTrue, reason: name);
    }
    for (final name in ['', ' ', 'A', 'Awa2', '12345', '--']) {
      expect(ApplicationFieldChecks.isPersonName(name), isFalse, reason: name);
    }
  });

  test('an identity or plate number has at least four characters and one figure', () {
    for (final number in ['ID-123456', 'AB 1234 MD', '1234']) {
      expect(ApplicationFieldChecks.isReferenceNumber(number), isTrue, reason: number);
    }
    for (final number in ['', '123', 'ABCD', '12@45', '----1']) {
      expect(ApplicationFieldChecks.isReferenceNumber(number), isFalse, reason: number);
    }
  });

  test('a contact number is a number of Mali or an international one', () {
    for (final number in ['70000001', '70 00 00 01', '+22370000001', '+33612345678']) {
      expect(ApplicationFieldChecks.isContactPhone(number), isTrue, reason: number);
    }
    for (final number in ['', '7000000', '700000012', '+123', '+2237000000', 'abcdefgh']) {
      expect(ApplicationFieldChecks.isContactPhone(number), isFalse, reason: number);
    }
  });
}
