import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> sent;
  String? answer;

  setUp(() {
    sent = [];
    answer = null;
  });

  Widget harness({
    List<String> reasons = const [],
    String? otherReason,
    VoidCallback? onDismiss,
    TargetPlatform platform = TargetPlatform.android,
  }) => MaterialApp(
    theme: ThemeData(platform: platform),
    home: Scaffold(
      body: AmansiReasonSheet(
        title: 'Refuser ?',
        message: 'Le client voit votre raison.',
        hintText: 'Message',
        submitLabel: 'Envoyer',
        dismissLabel: 'Garder',
        onDismiss: onDismiss,
        reasons: reasons,
        otherReason: otherReason,
        maxLength: 40,
        onSubmit: (reason) async {
          sent.add(reason);
          return answer;
        },
      ),
    ),
  );

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.text('Envoyer'));
    await tester.pump();
  }

  const reasons = ['Plat épuisé', 'Trop de commandes'];

  testWidgets('without ready reasons a text is required', (tester) async {
    await tester.pumpWidget(harness());
    await submit(tester);
    expect(sent, isEmpty);

    await tester.enterText(find.byType(TextField), '  Panne  ');
    await tester.pump();
    await submit(tester);
    expect(sent, ['Panne']);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('a ready reason is enough on $platform', (tester) async {
      await tester.pumpWidget(harness(reasons: reasons, otherReason: 'Autre', platform: platform));
      await submit(tester);
      expect(sent, isEmpty);

      await tester.tap(find.text('Plat épuisé'));
      await tester.pump();
      await submit(tester);
      expect(sent, ['Plat épuisé']);
    });
  }

  testWidgets('a message is added to the chosen reason', (tester) async {
    await tester.pumpWidget(harness(reasons: reasons, otherReason: 'Autre'));
    await tester.tap(find.text('Plat épuisé'));
    await tester.enterText(find.byType(TextField), 'Plus de riz.');
    await tester.pump();
    await submit(tester);

    expect(sent, ['Plat épuisé. Plus de riz.']);
  });

  testWidgets('another reason has to be written, and is sent alone', (tester) async {
    await tester.pumpWidget(harness(reasons: reasons, otherReason: 'Autre'));
    await tester.tap(find.text('Autre'));
    await tester.pump();
    await submit(tester);
    expect(sent, isEmpty);

    await tester.enterText(find.byType(TextField), 'Coupure');
    await tester.pump();
    await submit(tester);
    expect(sent, ['Coupure']);
  });

  testWidgets('the whole reason never passes the limit', (tester) async {
    await tester.pumpWidget(harness(reasons: reasons, otherReason: 'Autre'));
    await tester.enterText(find.byType(TextField), 'a' * 40);
    await tester.tap(find.text('Trop de commandes'));
    await tester.pump();
    await submit(tester);

    expect(sent.single.length, 40);
    expect(sent.single, startsWith('Trop de commandes. aaa'));
  });

  testWidgets('a refusal of the server is shown under the message', (tester) async {
    answer = 'Déjà annulée';
    await tester.pumpWidget(harness(reasons: reasons));
    await tester.tap(find.text('Plat épuisé'));
    await tester.pump();
    await submit(tester);
    await tester.pump();

    expect(find.text('Déjà annulée'), findsOneWidget);
  });

  testWidgets('it can be closed without answering', (tester) async {
    var dismissed = 0;
    await tester.pumpWidget(harness(reasons: reasons, onDismiss: () => dismissed++));
    await tester.tap(find.text('Garder'));

    expect(dismissed, 1);
    expect(sent, isEmpty);
  });

  testWidgets('can start from an earlier text, with its own button color', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiReasonSheet(
            title: 'Répondre',
            hintText: 'Message',
            submitLabel: 'Envoyer',
            initialText: 'Merci',
            submitColor: AmansiColors.primary,
            maxLength: 40,
            onSubmit: (reason) async {
              sent.add(reason);
              return null;
            },
          ),
        ),
      ),
    );
    await submit(tester);

    expect(sent, ['Merci']);
    expect(tester.widget<AmansiButton>(find.byType(AmansiButton)).backgroundColor, AmansiColors.primary);
  });

  testWidgets('a reason written without choosing one counts as another reason', (tester) async {
    await tester.pumpWidget(harness(reasons: reasons, otherReason: 'Autre raison'));

    await tester.enterText(find.byType(TextField), 'Un imprévu');
    await tester.pump();
    await submit(tester);

    expect(sent, ['Un imprévu']);
  });
}
