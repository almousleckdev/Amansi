import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/promotions/data/discount_kind.dart';
import 'package:vendor_app/features/promotions/data/offer_action.dart';
import 'package:vendor_app/features/promotions/data/offer_status.dart';
import 'package:vendor_app/features/promotions/presentation/drafts/campaign_draft.dart';
import 'package:vendor_app/features/promotions/presentation/drafts/coupon_draft.dart';
import 'package:vendor_app/features/promotions/presentation/drafts/promotion_draft.dart';

import '../../support/test_offers.dart';
import '../../support/test_orders.dart';

void main() {
  test('each state allows only its own actions', () {
    List<OfferAction> actions(OfferStatus status, {bool byPlatform = false}) => testPromotion(
      record: testRecord('midi', status: status, pausedByPlatform: byPlatform),
    ).actions;

    expect(actions(OfferStatus.draft), [OfferAction.submit, OfferAction.end]);
    expect(actions(OfferStatus.rejected), [OfferAction.submit, OfferAction.end]);
    expect(actions(OfferStatus.pendingApproval), [OfferAction.end]);
    expect(actions(OfferStatus.active), [OfferAction.pause, OfferAction.end]);
    expect(actions(OfferStatus.paused), [OfferAction.resume, OfferAction.end]);
    expect(actions(OfferStatus.paused, byPlatform: true), [OfferAction.end]);
    expect(actions(OfferStatus.ended), isEmpty);
  });

  test('only a draft, a paused or a refused offer is edited, and never a campaign', () {
    final editable = OfferStatus.values.where((status) => testCoupon(record: testRecord('c', status: status)).canEdit);
    expect(editable, {OfferStatus.draft, OfferStatus.paused, OfferStatus.rejected});
    expect(testCampaign(record: testRecord('c', status: OfferStatus.paused)).canEdit, isFalse);
  });

  test('a new promotion needs a name, a discount and places', () {
    final draft = PromotionDraft(now: noon);
    addTearDown(draft.dispose);
    expect((draft.isComplete, draft.hasChanges), (false, false));
    draft.name.text = 'Midi';
    draft.value.text = '12,5';
    expect(draft.isComplete, isTrue);
    expect(draft.details.terms.value, 1250);
    expect(draft.details.period.end.difference(draft.details.period.start), const Duration(days: 30));

    draft.value.text = '100,5';
    expect((draft.isPercentageTooHigh, draft.isComplete), (true, false));
    draft.value.text = '20';
    draft.chooseEverywhere(everywhere: false);
    expect(draft.isComplete, isFalse);
    draft.toggleLocation('aci');
    expect(draft.details.locationIds, ['aci']);
    draft.chooseEverywhere(everywhere: true);
    expect(draft.details.locationIds, isEmpty);
  });

  test('an amount of zero is refused, an empty one means no limit', () {
    final draft = PromotionDraft(now: noon);
    addTearDown(draft.dispose);
    draft.name.text = 'Midi';
    draft.value.text = '0';
    expect(draft.isComplete, isFalse);
    draft.value.text = '20';
    draft.budget.text = '0';
    expect(draft.isComplete, isFalse);
    draft.budget.text = '';
    expect(draft.details.budget, isNull);
  });

  test('an offer ends after it starts', () {
    final draft = CampaignDraft(now: noon)..name.text = 'Ramadan';
    addTearDown(draft.dispose);
    expect(draft.isComplete, isTrue);
    draft.changeEnd(draft.start);
    expect((draft.endsTooEarly, draft.isComplete), (true, false));
  });

  test('changing the kind of discount forgets the number and the ceiling', () {
    final draft = PromotionDraft(now: noon);
    addTearDown(draft.dispose);
    draft.value.text = '20';
    draft.maxDiscount.text = '2000';
    draft.chooseKind(DiscountKind.fixed);
    expect((draft.value.text, draft.maxDiscount.text), ('', ''));
  });

  test('a coupon is written in capitals and used once per customer unless changed', () {
    final draft = CouponDraft(now: noon);
    addTearDown(draft.dispose);
    draft.value.text = '1000';
    draft.code.text = 'ab1';
    expect(draft.isComplete, isFalse);
    draft.code.text = 'bamako10';
    expect(draft.isComplete, isTrue);
    expect((draft.details.code, draft.details.customerLimit, draft.details.listed), ('BAMAKO10', 1, true));
    expect(draft.details.terms.kind, DiscountKind.fixed);
  });

  test('an offer that exists opens unchanged', () {
    final promotion = testPromotion(locationIds: ['aci'], campaignId: 'c-1');
    final draft = PromotionDraft(now: noon, promotion: promotion);
    addTearDown(draft.dispose);
    expect(draft.hasChanges, isFalse);
    expect(draft.details.toJson(), promotion.details.toJson());
  });
}
