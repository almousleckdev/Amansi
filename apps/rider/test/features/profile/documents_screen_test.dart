import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/profile/presentation/providers/document_file_picker_provider.dart';
import 'package:rider_app/features/profile/presentation/screens/documents_screen.dart';
import 'package:rider_app/features/support/presentation/screens/report_issue_screen.dart';

import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> open(WidgetTester tester, {String? picked}) async {
    await app.pump(
      tester,
      const DocumentsScreen(),
      surface: const Size(1200, 4000),
      extraOverrides: [documentFilePickerProvider.overrideWithValue((_) async => picked)],
    );
    await settle(tester);
  }

  testWidgets('shows every document with its state and expiry', (tester) async {
    await open(tester);

    expect(find.text('Permis de conduire'), findsOneWidget);
    expect(find.text('Expiré'), findsOneWidget);
    expect(find.text('Valide'), findsOneWidget);
    expect(find.text('Sans date d\'expiration'), findsWidgets);
    expect(find.textContaining('Expire le'), findsWidgets);
  });

  testWidgets('only the documents that can be renewed offer an upload button', (tester) async {
    await open(tester);

    expect(find.text('Envoyer un nouveau'), findsNWidgets(3));
    expect(find.text('Pièce d\'identité (recto)'), findsOneWidget);
  });

  testWidgets('uploading a new document asks for its expiry date and sends both', (tester) async {
    await open(tester, picked: '/tmp/licence.pdf');

    await tester.tap(find.text('Envoyer un nouveau').first);
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);

    expect(app.profile.renewedDocuments, hasLength(1));
    expect(app.profile.renewedDocuments.single, startsWith('LICENSE_FRONT|/tmp/licence.pdf|'));
    expect(find.text('Document envoyé. Notre équipe a été prévenue.'), findsOneWidget);
  });

  testWidgets('cancelling the file choice sends nothing', (tester) async {
    await open(tester);

    await tester.tap(find.text('Envoyer un nouveau').first);
    await settle(tester);

    expect(app.profile.renewedDocuments, isEmpty);
  });

  testWidgets('a document without an expiry date lets the rider add one', (tester) async {
    await open(tester);

    await tester.tap(find.text('Ajouter la date d\'expiration'));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);

    expect(app.profile.expiryUpdates.single, startsWith('LICENSE_BACK|'));
    expect(find.text('Date d\'expiration enregistrée'), findsOneWidget);
  });

  testWidgets('the identity card is changed through a support request', (tester) async {
    await open(tester);

    await tester.scrollUntilVisible(
      find.text('Demander une modification'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    await tester.tap(find.text('Demander une modification'));
    await settle(tester);

    expect(find.byType(ReportIssueScreen), findsOneWidget);
  });
}
