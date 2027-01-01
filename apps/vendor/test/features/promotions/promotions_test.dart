import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/widgets/action_button.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/promotions/data/campaign_details.dart';
import 'package:vendor_app/features/promotions/data/coupon_details.dart';
import 'package:vendor_app/features/promotions/data/offer_status.dart';
import 'package:vendor_app/features/promotions/data/promotion_details.dart';
import 'package:vendor_app/features/promotions/presentation/screens/promotions_screen.dart';

import '../../support/test_location.dart';
import '../../support/test_offers.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, [String? tab]) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 2400);
    addTearDown(tester.view.reset);
    await app.open(tester);
    await tap(tester, 'Restaurant');
    await tap(tester, 'Promotions');
    if (tab != null) await tap(tester, tab);
  }

  Future<void> write(WidgetTester tester, int field, String text) async {
    await tester.enterText(find.byType(EditableText).at(field), text);
    await tester.pumpAndSettle();
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  bool canSave(WidgetTester tester) => tester.widget<ActionButton>(find.byType(ActionButton)).onPressed != null;

  testWidgets('each tab shows its offers with their state, uses and cost', (tester) async {
    app.offers.offers = [
      testPromotion(record: testRecord('midi', uses: 12, amountGiven: 24000)),
      testCoupon(record: testRecord('bamako', status: OfferStatus.paused)),
      testCampaign(),
    ];
    await open(tester);
    expect(find.text('Midi à petit prix'), findsOneWidget);
    expect(find.text('20 % de réduction'), findsOneWidget);
    expect(find.text('En cours'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.textContaining('24'), findsWidgets);

    await tap(tester, 'Coupons');
    expect(find.text('BAMAKO10'), findsOneWidget);
    expect(find.text('En pause'), findsOneWidget);

    await tap(tester, 'Campagnes');
    expect(find.text('Ramadan'), findsOneWidget);
    expect(find.text('2 offres, 1 coupon'), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('an offer whose dates have passed is not shown as running', (tester) async {
    app.offers.offers = [testPromotion()];
    app.now = testPeriod.end.add(const Duration(days: 1));
    await open(tester);
    expect(find.text('Expirée'), findsOneWidget);
    expect(find.text('En cours'), findsNothing);
  });

  Future<void> swipe(WidgetTester tester, String title, double distance) async {
    await tester.drag(find.text(title), Offset(distance, 0));
    await tester.pumpAndSettle();
  }

  for (final distance in [-380.0, 380.0]) {
    testWidgets('a finished offer is swiped away by $distance', (tester) async {
      app.offers.offers = [testPromotion(record: testRecord('fini', status: OfferStatus.ended))];
      await open(tester);

      await swipe(tester, 'Midi à petit prix', distance);
      await tap(tester, 'Annuler');
      expect(app.offers.actions, isEmpty);
      expect(find.text('Midi à petit prix'), findsOneWidget);

      await swipe(tester, 'Midi à petit prix', distance);
      await tap(tester, 'Retirer');
      expect(app.offers.actions, ['remove fini']);
      expect(find.text('Midi à petit prix'), findsNothing);
    }, variant: bothPlatforms);
  }

  testWidgets('a running offer cannot be swiped away', (tester) async {
    app.offers.offers = [testPromotion()];
    await open(tester);
    await swipe(tester, 'Midi à petit prix', -380);
    expect(find.text('Retirer'), findsNothing);
    expect(find.textContaining('Glissez une offre'), findsNothing);
  });

  testWidgets('an offer whose dates have passed is swiped away too', (tester) async {
    app.offers.offers = [testPromotion()];
    app.now = testPeriod.end.add(const Duration(days: 1));
    await open(tester);
    expect(find.textContaining('Glissez une offre'), findsOneWidget);

    await swipe(tester, 'Midi à petit prix', -380);
    await tap(tester, 'Retirer');

    expect(app.offers.actions, hasLength(1));
  });

  testWidgets('an offer the server keeps comes back in the list', (tester) async {
    app.offers
      ..offers = [testPromotion(record: testRecord('fini', status: OfferStatus.ended))]
      ..actionFailure = const ApiException(kind: ApiErrorKind.network);
    await open(tester);

    await swipe(tester, 'Midi à petit prix', -380);
    await tap(tester, 'Retirer');

    expect(find.text('Midi à petit prix'), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('a new offer is saved as a draft', (tester) async {
    await open(tester);
    await tap(tester, 'Nouvelle offre');
    expect(canSave(tester), isFalse);
    await write(tester, 0, 'Midi');
    await write(tester, 2, '20');
    await tap(tester, 'Enregistrer');

    final (id, details) = app.offers.saved.single;
    expect(id, isNull);
    expect((details as PromotionDetails).terms.value, 2000);
    expect(find.byType(PromotionsScreen), findsOneWidget);
    expect(find.textContaining('brouillon'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('an offer can be kept to one address', (tester) async {
    app.locations.locations = [testLocation(), testLocation(id: 'aci', name: 'ACI 2000')];
    await open(tester);
    await tap(tester, 'Nouvelle offre');
    await write(tester, 0, 'Midi');
    await write(tester, 2, '20');
    await tap(tester, 'Certaines adresses');
    expect(canSave(tester), isFalse);
    await tap(tester, 'ACI 2000');
    await tap(tester, 'Enregistrer');

    expect((app.offers.saved.single.$2 as PromotionDetails).locationIds, ['aci']);
    await letMessageGo(tester);
  });

  testWidgets('a taken code is explained and nothing typed is lost', (tester) async {
    await open(tester, 'Coupons');
    await tap(tester, 'Nouveau coupon');
    await write(tester, 0, 'fete2027');
    await write(tester, 2, '1000');
    app.offers.actionFailure = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'COUPON_CODE_TAKEN');
    await tap(tester, 'Enregistrer');
    expect(find.textContaining('déjà utilisé'), findsOneWidget);
    expect(find.text('FETE2027'), findsOneWidget);
    await letMessageGo(tester);

    app.offers.actionFailure = null;
    await tap(tester, 'Enregistrer');
    expect((app.offers.saved.single.$2 as CouponDetails).code, 'FETE2027');
    await letMessageGo(tester);
  });

  testWidgets('a campaign is created and an offer joins it', (tester) async {
    app.offers.offers = [
      testCampaign(),
      testCampaign(
        record: testRecord('old', status: OfferStatus.ended),
        name: 'Tabaski',
      ),
    ];
    await open(tester, 'Campagnes');
    await tap(tester, 'Nouvelle campagne');
    await write(tester, 0, 'Noël');
    await tap(tester, 'Enregistrer');
    expect((app.offers.saved.single.$2 as CampaignDetails).name, 'Noël');
    await letMessageGo(tester);

    await tap(tester, 'Offres');
    await tap(tester, 'Nouvelle offre');
    await write(tester, 0, 'Midi');
    await write(tester, 2, '20');
    await tap(tester, 'Aucune campagne');
    expect(find.text('Tabaski'), findsNothing);
    await tap(tester, 'Ramadan');
    await tap(tester, 'Enregistrer');
    expect((app.offers.saved.last.$2 as PromotionDetails).campaignId, 'ramadan');
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('publishing says when Naddina has to approve', (tester) async {
    app.offers
      ..offers = [testPromotion(record: testRecord('midi', status: OfferStatus.draft))]
      ..answer = OfferStatus.pendingApproval;
    await open(tester);
    await tap(tester, 'Midi à petit prix');
    await tap(tester, 'Publier');

    expect(app.offers.actions, ['submit midi']);
    expect(find.textContaining('envoyée à Naddina'), findsOneWidget);
    expect(find.byType(PromotionsScreen), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('a refused offer shows why, is corrected and sent again', (tester) async {
    app.offers.offers = [
      testPromotion(
        record: testRecord('midi', status: OfferStatus.rejected, rejectionReason: 'Trop généreuse'),
      ),
    ];
    await open(tester);
    await tap(tester, 'Midi à petit prix');
    expect(find.text('Trop généreuse'), findsOneWidget);
    expect(find.text('Envoyer à nouveau'), findsOneWidget);
    await tap(tester, 'Modifier');
    expect(canSave(tester), isFalse);
    await write(tester, 2, '10');
    await tap(tester, 'Enregistrer');

    final (id, details) = app.offers.saved.single;
    expect((id, (details as PromotionDetails).terms.value), ('midi', 1000));
    await letMessageGo(tester);
  });

  testWidgets('ending asks first, because it is final', (tester) async {
    app.offers.offers = [testPromotion()];
    await open(tester);
    await tap(tester, 'Midi à petit prix');
    await tap(tester, 'Terminer');
    expect(find.textContaining('définitif'), findsOneWidget);
    await tap(tester, 'Annuler');
    expect(app.offers.actions, isEmpty);

    app.offers.answer = OfferStatus.ended;
    await tap(tester, 'Terminer');
    await tap(tester, 'Terminer');
    expect(app.offers.actions, ['end midi']);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('what Naddina paused is not resumed here', (tester) async {
    app.offers.offers = [
      testCampaign(record: testRecord('ramadan', status: OfferStatus.paused, pausedByPlatform: true)),
    ];
    await open(tester, 'Campagnes');
    await tap(tester, 'Ramadan');
    expect(find.text('Reprendre'), findsNothing);
    expect(find.textContaining('Naddina a mis en pause'), findsOneWidget);
    expect(find.text('Contacter Naddina'), findsOneWidget);
  });

  testWidgets('a refused action keeps the offer open and explains', (tester) async {
    app.offers
      ..offers = [testPromotion()]
      ..actionFailure = const ApiException(kind: ApiErrorKind.network);
    await open(tester);
    await tap(tester, 'Midi à petit prix');
    await tap(tester, 'Mettre en pause');
    expect(find.text('Mettre en pause'), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('staff look at the offers and change nothing', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderUpdate, VendorPermission.promotionRead},
    );
    app.offers.offers = [testPromotion()];
    await open(tester);
    expect(find.byType(ActionButton), findsNothing);
    await tap(tester, 'Midi à petit prix');
    expect(find.byType(AmansiMenuRow), findsNothing);
    expect(find.byType(ActionButton), findsNothing);
  });

  testWidgets('without network the list can be tried again', (tester) async {
    app.offers.listFailure = const ApiException(kind: ApiErrorKind.network);
    await open(tester);
    app.offers
      ..listFailure = null
      ..offers = [testPromotion()];
    await tap(tester, 'Réessayer');
    expect(find.text('Midi à petit prix'), findsOneWidget);
  });

  testWidgets('the list follows the answer of Naddina while it is open', (tester) async {
    app.offers.offers = [testPromotion(record: testRecord('midi', status: OfferStatus.pendingApproval))];
    await open(tester);
    expect(find.text('En attente de Naddina'), findsOneWidget);

    app.offers.offers = [testPromotion()];
    app.push.arrivalController.add(const PushTap(type: 'OFFER_APPROVED'));
    await tester.pumpAndSettle();
    expect(find.text('En cours'), findsOneWidget);
  });
}
