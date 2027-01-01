import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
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
import 'package:vendor_app/features/promotions/data/dish_example.dart';
import 'package:vendor_app/features/promotions/data/offer_period.dart';
import 'package:vendor_app/features/promotions/data/offer_status.dart';
import 'package:vendor_app/features/promotions/data/promotion_details.dart';
import 'package:vendor_app/features/promotions/data/promotion_hours.dart';
import 'package:vendor_app/features/promotions/data/feast.dart';
import 'package:vendor_app/features/promotions/data/promotion_occasion.dart';
import 'package:vendor_app/features/promotions/data/promotion_preview.dart';
import 'package:vendor_app/features/promotions/data/promotion_selection.dart';
import 'package:vendor_app/features/promotions/data/selection_kind.dart';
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

  Future<void> reachDiscount(WidgetTester tester, {String occasion = 'Ouverture'}) async {
    await tap(tester, occasion);
    await tap(tester, 'Continuer');
    await tap(tester, 'Continuer');
    await tap(tester, '-20 %');
  }

  testWidgets('each tab shows its offers with their state, uses and cost', (tester) async {
    app.offers.offers = [
      testPromotion(record: testRecord('midi', uses: 12, amountGiven: 24000, sales: 218000, newCustomers: 7)),
      testCoupon(record: testRecord('bamako', status: OfferStatus.paused)),
      testCampaign(),
    ];
    await open(tester);
    expect(find.text('Midi à petit prix'), findsOneWidget);
    expect(find.text('20 % de réduction'), findsOneWidget);
    expect(find.text('En cours'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('nouveaux clients'), findsOneWidget);
    expect(find.text('FCFA de ventes'), findsOneWidget);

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

  testWidgets('a promotion is made in three steps and is online at once', (tester) async {
    app.offers.previewAnswer = const PromotionPreview(
      example: DishExample(dishName: 'Yassa', price: 3000, discount: 600, customerPays: 2400, restaurantReceives: 2400),
    );
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    expect(canSave(tester), isFalse);
    await tap(tester, 'Ouverture');
    await tap(tester, 'Continuer');
    await tap(tester, 'Catégories');
    expect(canSave(tester), isFalse);
    await tester.tap(find.text('Plats').first);
    await tester.pumpAndSettle();
    expect(canSave(tester), isFalse);
    await tap(tester, 'Yassa');
    await tap(tester, 'Continuer avec 1 plat');
    expect(canSave(tester), isFalse);
    await tap(tester, '-20 %');
    expect(find.textContaining('Pour Yassa'), findsOneWidget);
    expect(find.text('Vous recevez'), findsOneWidget);
    await tap(tester, 'Publier');

    final (id, saved) = app.offers.saved.single;
    final details = saved as PromotionDetails;
    expect((id, details.name, details.terms.value), (null, "Offre d'ouverture", 2000));
    expect((details.occasion, details.selection.itemIds.single), (PromotionOccasion.opening, 'yassa'));
    expect(app.offers.actions, ['submit new']);
    expect(find.byType(PromotionsScreen), findsOneWidget);
    expect(find.text('En ligne pour vos clients'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  Future<void> reachDiscountOn(WidgetTester tester, List<String> dishes) async {
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    await tap(tester, 'Ouverture');
    await tap(tester, 'Continuer');
    await tap(tester, 'Plats');
    for (final dish in dishes) {
      await tap(tester, dish);
    }
    await tap(tester, 'Continuer avec ${dishes.length} plat${dishes.length > 1 ? 's' : ''}');
  }

  testWidgets('one bought one free asks no amount', (tester) async {
    app.offers.previewAnswer = const PromotionPreview(
      example: DishExample(
        dishName: 'Yassa',
        price: 6000,
        discount: 3000,
        customerPays: 3000,
        restaurantReceives: 3000,
      ),
    );
    await reachDiscountOn(tester, ['Yassa']);
    expect(find.text('Menu à prix fixe'), findsNothing);
    await tap(tester, '1 acheté, 1 offert');
    expect(find.textContaining('Pour 2 × Yassa'), findsOneWidget);
    await tap(tester, 'Publier');

    final terms = (app.offers.saved.single.$2 as PromotionDetails).terms;
    expect((terms.kind, terms.value), (DiscountKind.oneFree, 1));
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('a set menu asks its price', (tester) async {
    await reachDiscountOn(tester, ['Yassa', 'Bissap']);
    await tap(tester, 'Menu à prix fixe');
    expect(find.text('Prix du menu'), findsOneWidget);
    expect(canSave(tester), isFalse);
    await write(tester, 0, '3000');
    await tap(tester, 'Publier');

    final details = app.offers.saved.single.$2 as PromotionDetails;
    expect((details.terms.kind, details.terms.value), (DiscountKind.setPrice, 3000));
    expect(details.selection.itemIds, unorderedEquals(['yassa', 'bissap']));
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('going back to the whole menu gives up the free dish', (tester) async {
    await reachDiscountOn(tester, ['Yassa']);
    await tap(tester, '1 acheté, 1 offert');
    await tester.tap(find.byType(AmansiBackButton));
    await tester.pumpAndSettle();
    await tap(tester, 'Toute la carte');
    await tap(tester, 'Continuer');
    expect(find.text('1 acheté, 1 offert'), findsNothing);
    expect(canSave(tester), isFalse);
  });

  testWidgets('a whole category is chosen, or opened to leave a dish out', (tester) async {
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    await tap(tester, 'Soir de match');
    await tap(tester, 'Continuer');
    await tap(tester, 'Catégories');
    await tap(tester, 'Boissons');
    expect(find.text('1 plat, choisi'), findsOneWidget);
    await tester.tap(find.text('Plats').last);
    await tester.pumpAndSettle();
    expect(find.text('2 plats, tous choisis'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate((widget) => widget is AmansiIconButton && widget.tooltip == 'Voir les plats de Plats'),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Yassa');
    expect(find.text('1 plat sur 2'), findsOneWidget);
    expect(find.text('Continuer avec 2 plats'), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('a feast of the calendar proposes its name and its dates', (tester) async {
    app.offers.calendar = [
      Feast.fromJson(const {'id': 'f-1', 'name': 'Tabaski', 'startsOn': '2030-04-13', 'endsOn': '2030-04-15'}),
      const Feast(id: 'f-2', name: 'Maouloud'),
    ];
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    expect(find.text('13 avr. – 15 avr.'), findsOneWidget);
    expect(find.text('Date à confirmer'), findsOneWidget);
    await reachDiscount(tester, occasion: 'Tabaski');
    await tap(tester, 'Publier');

    final details = app.offers.saved.single.$2 as PromotionDetails;
    expect((details.name, details.occasion, details.feastId), ('Tabaski', PromotionOccasion.feast, 'f-1'));
    expect(details.period.start, DateTime(2030, 4, 13));
    expect(details.period.end, DateTime(2030, 4, 15, 23, 59));
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('leaving a feast for another occasion gives back the usual dates', (tester) async {
    app.offers.calendar = [
      Feast.fromJson(const {'id': 'f-1', 'name': 'Tabaski', 'startsOn': '2030-04-13', 'endsOn': '2030-04-15'}),
    ];
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    await tap(tester, 'Tabaski');
    await reachDiscount(tester);
    await tap(tester, 'Publier');

    final details = app.offers.saved.single.$2 as PromotionDetails;
    expect((details.occasion, details.feastId), (PromotionOccasion.opening, null));
    expect(details.period.start.year, isNot(2030));
    await letMessageGo(tester);
  });

  testWidgets('a promotion can be kept to one address', (tester) async {
    app.locations.locations = [testLocation(), testLocation(id: 'aci', name: 'ACI 2000')];
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    await reachDiscount(tester);
    await tap(tester, 'Certaines adresses');
    expect(canSave(tester), isFalse);
    await tap(tester, 'ACI 2000');
    await tap(tester, 'Publier');

    expect((app.offers.saved.single.$2 as PromotionDetails).locationIds, ['aci']);
    await letMessageGo(tester);
  });

  testWidgets('a dish whose price was just raised stops the promotion', (tester) async {
    app.offers.previewAnswer = const PromotionPreview(recentlyRaisedDishes: ['Yassa']);
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    await reachDiscount(tester);
    expect(find.textContaining('moins de 7 jours : Yassa'), findsOneWidget);
    expect(canSave(tester), isFalse);
  });

  testWidgets('a discount above 70 % cannot be published', (tester) async {
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    await reachDiscount(tester);
    await tap(tester, 'Autre');
    await write(tester, 0, '71');
    expect(find.text('70 % au maximum'), findsOneWidget);
    expect(canSave(tester), isFalse);
    await write(tester, 0, '70');
    expect(canSave(tester), isTrue);
  });

  testWidgets('a second try after a failed publication does not create it twice', (tester) async {
    app.offers.publishFailure = const ApiException(kind: ApiErrorKind.network);
    await open(tester);
    await tap(tester, 'Nouvelle promotion');
    await reachDiscount(tester);
    await tap(tester, 'Publier');
    expect(find.byType(PromotionsScreen), findsNothing);
    await letMessageGo(tester);

    app.offers.publishFailure = null;
    await tap(tester, 'Publier');
    expect([for (final (id, _) in app.offers.saved) id], [null, 'new']);
    expect(app.offers.actions, ['submit new']);
    await letMessageGo(tester);
  });

  testWidgets('a finished promotion is done again as a new one', (tester) async {
    app.offers.offers = [testPromotion(record: testRecord('fini', status: OfferStatus.ended))];
    await open(tester);
    expect(find.text('Terminées'), findsOneWidget);
    await tap(tester, 'Refaire');
    await tap(tester, 'Continuer');
    await tap(tester, 'Continuer');
    await tap(tester, 'Publier');

    final (id, details) = app.offers.saved.single;
    expect((id, (details as PromotionDetails).name), (null, 'Midi à petit prix'));
    expect(details.period.start, app.now);
    await letMessageGo(tester);
  });

  testWidgets('a promotion that starts later waits under Bientôt', (tester) async {
    app.offers.offers = [
      testPromotion(
        period: OfferPeriod(start: testPeriod.end, end: testPeriod.end.add(const Duration(days: 2))),
        selection: const PromotionSelection(SelectionKind.dishes, ['yassa']),
        hours: const PromotionHours(weekdays: {1, 2, 3, 4}, from: 15 * 60, until: 17 * 60),
      ),
    ];
    await open(tester);
    expect(find.text('Bientôt'), findsOneWidget);
    expect(find.textContaining('1 plat · Lundi à jeudi, 15:00 à 17:00'), findsOneWidget);
  });

  testWidgets('a promotion refused before is corrected and published', (tester) async {
    app.offers.offers = [
      testPromotion(
        record: testRecord('midi', status: OfferStatus.rejected, rejectionReason: 'Trop généreuse'),
      ),
    ];
    await open(tester);
    await tap(tester, 'Midi à petit prix');
    expect(find.text('Trop généreuse'), findsOneWidget);
    await tap(tester, 'Modifier');
    await tap(tester, 'Continuer');
    await tap(tester, 'Continuer');
    await tap(tester, '-10 %');
    await tap(tester, 'Publier');

    final (id, details) = app.offers.saved.single;
    expect((id, (details as PromotionDetails).terms.value), ('midi', 1000));
    expect(app.offers.actions, ['submit midi']);
    await letMessageGo(tester);
  });

  testWidgets('a promotion Naddina paused can be corrected but not put back online', (tester) async {
    app.offers.offers = [
      testPromotion(
        record: testRecord('midi', status: OfferStatus.paused, pausedByPlatform: true, pauseReason: 'Photo trompeuse'),
      ),
    ];
    await open(tester);
    await tap(tester, 'Midi à petit prix');
    expect(find.text('Photo trompeuse'), findsOneWidget);
    await tap(tester, 'Modifier');
    await tap(tester, 'Continuer');
    await tap(tester, 'Continuer');
    await tap(tester, '-10 %');
    await tap(tester, 'Enregistrer');
    expect(app.offers.saved.single.$1, 'midi');
    expect(app.offers.actions, isEmpty);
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
    await tap(tester, 'Nouvelle promotion');
    await reachDiscount(tester);
    await tap(tester, 'Plus de réglages');
    await tap(tester, 'Aucune campagne');
    expect(find.text('Tabaski'), findsNothing);
    await tap(tester, 'Ramadan');
    await tap(tester, 'Publier');
    expect((app.offers.saved.last.$2 as PromotionDetails).campaignId, 'ramadan');
    await letMessageGo(tester);
  }, variant: bothPlatforms);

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

  testWidgets('the list follows what Naddina does while it is open', (tester) async {
    app.offers.offers = [testPromotion(record: testRecord('midi', status: OfferStatus.draft))];
    await open(tester);
    expect(find.text('Brouillon'), findsOneWidget);

    app.offers.offers = [testPromotion()];
    app.push.arrivalController.add(const PushTap(type: 'OFFER_APPROVED'));
    await tester.pumpAndSettle();
    expect(find.text('En cours'), findsOneWidget);
  });
}
