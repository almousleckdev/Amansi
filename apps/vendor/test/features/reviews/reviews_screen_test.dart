import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';

import '../../support/test_reviews.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  const messageStays = Duration(seconds: 3);
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder textButton(String label) => find.widgetWithText(AmansiTextButton, label);

  Future<void> openReviews(WidgetTester tester) async {
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text('Avis'));
  }

  testWidgets('shows the average and every review, then only those without a reply', (tester) async {
    app.reviews.reviews = [testReview('r1'), testReview('r2', name: 'Awa T.', reply: 'Merci Awa')];
    await openReviews(tester);

    expect(find.text('12 avis'), findsOneWidget);
    expect(find.text('Moussa K.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Merci Awa'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Votre réponse'), findsOneWidget);

    await tap(tester, find.text('À répondre'));
    expect(find.text('Moussa K.'), findsOneWidget);
    expect(find.text('Awa T.'), findsNothing);
  }, variant: phones);

  testWidgets('a reply is published and can be corrected', (tester) async {
    app.reviews.reviews = [testReview('r1')];
    await openReviews(tester);
    await tap(tester, textButton('Répondre'));
    expect(find.text('Votre réponse est publique.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '  Merci Moussa ');
    await tester.pump();
    await tap(tester, find.widgetWithText(AmansiButton, 'Publier la réponse'));

    expect(app.reviews.actions, ['reply r1 Merci Moussa']);
    expect(find.text('Merci Moussa'), findsOneWidget);

    await tap(tester, textButton('Modifier la réponse'));
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, 'Merci Moussa');
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('a reply that fails keeps the text and says why', (tester) async {
    app.reviews.reviews = [testReview('r1')];
    app.reviews.actionFailure = const ApiException(kind: ApiErrorKind.conflict, code: 'REVIEW_HIDDEN');
    await openReviews(tester);
    await tap(tester, textButton('Répondre'));
    await tester.enterText(find.byType(EditableText), 'Merci');
    await tester.pump();
    await tap(tester, find.widgetWithText(AmansiButton, 'Publier la réponse'));

    expect(find.text('Naddina a retiré cet avis.'), findsOneWidget);
    expect(find.text('Merci'), findsOneWidget);
  });

  testWidgets('a review can be reported once', (tester) async {
    app.reviews.reviews = [testReview('r1')];
    await openReviews(tester);
    await tap(tester, textButton('Signaler'));
    await tap(tester, find.text('Pas un vrai client'));

    expect(app.reviews.actions, ['report r1 FAKE']);
    expect(textButton('Signaler'), findsNothing);
    expect(tester.widget<AmansiTextButton>(textButton('Signalé')).onPressed, isNull);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('a review removed by the platform can no longer be answered', (tester) async {
    app.reviews.reviews = [testReview('r1', hidden: true)];
    await openReviews(tester);

    expect(find.text('Retiré par Naddina'), findsOneWidget);
    expect(find.byType(AmansiTextButton), findsNothing);
  });

  testWidgets('staff read the reviews without answering them', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.reviewRead},
    );
    app.reviews.reviews = [testReview('r1')];
    await openReviews(tester);

    expect(find.text('Moussa K.'), findsOneWidget);
    expect(find.byType(AmansiTextButton), findsNothing);
  });

  testWidgets('a new review appears while the list is open', (tester) async {
    await openReviews(tester);
    expect(find.text('Aucun avis ici'), findsOneWidget);
    app.reviews.reviews = [testReview('r1')];
    app.push.arrivalController.add(const PushTap(type: 'REVIEW_RECEIVED'));
    await tester.pumpAndSettle();

    expect(find.text('Moussa K.'), findsOneWidget);
  });
}
