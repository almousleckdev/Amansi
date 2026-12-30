import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child, {TargetPlatform platform = TargetPlatform.android}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(body: child),
        ),
      );

  ApplicationDocumentCard card({String? url, bool? added}) => ApplicationDocumentCard(
    title: 'Passport',
    icon: AmansiIcons.document,
    url: url,
    pickedPath: null,
    uploading: false,
    missingLabel: 'To add',
    missingIsProblem: false,
    added: added,
    onTap: () {},
  );

  testWidgets('a document is added once it is uploaded or kept on the phone', (tester) async {
    await show(tester, card());
    expect(find.text('To add'), findsOneWidget);
    await show(tester, card(added: true));
    expect(find.text('Added'), findsOneWidget);
  });

  testWidgets('a wrong text is explained under the field', (tester) async {
    await show(tester, ApplicationTextField(controller: TextEditingController(), hint: 'Email', error: 'Wrong email'));
    expect(find.text('Wrong email'), findsOneWidget);
  });

  testWidgets('a section folds away', (tester) async {
    await show(tester, const ApplicationSection(title: 'Owner', children: [Text('content')]));
    await tester.tap(find.text('Owner'));
    await tester.pump();
    expect(find.text('content'), findsNothing);
  });

  testWidgets('the form sends only when it is ready', (tester) async {
    var sent = 0;
    await show(tester, const ApplicationFormLayout(submitLabel: 'Send', onSubmit: null, children: [Text('fields')]));
    expect(tester.widget<AmansiButton>(find.byType(AmansiButton)).onPressed, isNull);

    await show(tester, ApplicationFormLayout(submitLabel: 'Send', onSubmit: () => sent++, children: const []));
    await tester.tap(find.text('Send'));
    expect(sent, 1);
  });

  testWidgets('the progress card shows the three steps', (tester) async {
    await show(tester, const ApplicationProgressCard(approved: false));
    expect(find.text('Application sent'), findsOneWidget);
    expect(find.text('Account activated'), findsOneWidget);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('a PDF is offered only when it is allowed on $platform', (tester) async {
      for (final allowed in [true, false]) {
        await show(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () => const DocumentPathPicker().pick(context, allowPdf: allowed),
              child: const Text('open'),
            ),
          ),
          platform: platform,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.text('Take a photo'), findsOneWidget);
        expect(find.text('Choose a PDF file'), allowed ? findsOneWidget : findsNothing);
        Navigator.of(tester.element(find.text('Take a photo'))).pop();
        await tester.pumpAndSettle();
      }
    });
  }
}
