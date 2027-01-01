import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/promotions/data/api_offer_repository.dart';
import 'package:vendor_app/features/promotions/data/campaign.dart';
import 'package:vendor_app/features/promotions/data/campaign_details.dart';
import 'package:vendor_app/features/promotions/data/coupon.dart';
import 'package:vendor_app/features/promotions/data/offer_action.dart';
import 'package:vendor_app/features/promotions/data/offer_kind.dart';
import 'package:vendor_app/features/promotions/data/offer_status.dart';
import 'package:vendor_app/features/promotions/data/promotion.dart';
import 'package:vendor_app/features/promotions/data/promotion_audience.dart';
import 'package:vendor_app/features/promotions/data/promotion_hours.dart';
import 'package:vendor_app/features/promotions/data/promotion_occasion.dart';
import 'package:vendor_app/features/promotions/data/promotion_selection.dart';
import 'package:vendor_app/features/promotions/data/selection_kind.dart';

import '../../support/test_offers.dart';

void main() {
  late RecordingHttpAdapter server;
  late ApiOfferRepository offers;

  setUp(() {
    server = RecordingHttpAdapter();
    offers = ApiOfferRepository(server.client);
  });

  Map<String, dynamic> common(String status) => {
    'id': 'o-1',
    'status': status,
    'pausedByPlatform': false,
    'uses': 12,
    'amountGiven': 24000,
    'validFrom': '2026-12-01T00:00:00Z',
    'validUntil': '2027-01-01T00:00:00Z',
  };

  void answerWith(Map<String, dynamic> item) => server.nextResponse = {
    'items': [item],
    'page': 0,
    'size': 20,
    'total': 1,
  };

  test('reads a promotion with its limits and why it was refused', () async {
    answerWith({
      ...common('REJECTED'),
      'rejectionReason': 'Trop généreuse',
      'pauseReason': 'Photo trompeuse',
      'sales': 218000,
      'newCustomers': 31,
      'occasion': 'QUIET_HOURS',
      'selection': 'DISHES',
      'itemIds': ['yassa'],
      'activeDays': ['MONDAY', 'THURSDAY'],
      'activeFrom': '15:00:00',
      'activeUntil': '17:30:00',
      'campaignId': 'c-1',
      'name': 'Midi',
      'description': null,
      'scope': 'LOCATIONS',
      'locationIds': ['aci'],
      'audience': 'NEW_CUSTOMERS',
      'target': 'FOOD',
      'kind': 'PERCENTAGE',
      'value': 1250,
      'maxDiscount': 2000,
      'minimumOrder': 5000,
      'perCustomerLimit': 1,
      'totalUsageLimit': 100,
      'totalBudget': 90000,
    });

    final page = await offers.list(OfferKind.promotion, page: 0, size: 20);
    final promotion = page.items.single as Promotion;

    expect(server.path, startsWith('/api/v1/vendor/promotions'));
    expect(promotion.record.status, OfferStatus.rejected);
    expect(promotion.record.rejectionReason, 'Trop généreuse');
    expect((promotion.record.uses, promotion.record.amountGiven), (12, 24000));
    expect(promotion.period.end, DateTime.utc(2027));
    expect(promotion.details.audience, PromotionAudience.newCustomers);
    expect(promotion.details.locationIds, ['aci']);
    expect((promotion.details.customerLimit, promotion.details.totalLimit, promotion.details.budget), (1, 100, 90000));
    expect((promotion.record.sales, promotion.record.newCustomers), (218000, 31));
    expect(promotion.record.pauseReason, 'Photo trompeuse');
    expect(promotion.details.occasion, PromotionOccasion.quietHours);
    expect(
      (promotion.details.selection.kind, promotion.details.selection.itemIds.single),
      (SelectionKind.dishes, 'yassa'),
    );
    expect(promotion.details.hours?.weekdays, {1, 4});
    expect((promotion.details.hours?.from, promotion.details.hours?.until), (15 * 60, 17 * 60 + 30));
    expect((promotion.discount.value, promotion.discount.maxDiscount), (1250, 2000));
  });

  test('reads a coupon and a campaign', () async {
    answerWith({
      ...common('ACTIVE'),
      'code': 'BAMAKO10',
      'target': 'FOOD',
      'kind': 'FIXED',
      'value': 1000,
      'usageLimitTotal': 50,
      'usageLimitPerCustomer': 1,
      'listed': false,
    });
    final coupon = (await offers.list(OfferKind.coupon, page: 0, size: 20)).items.single as Coupon;
    expect((coupon.title, coupon.details.listed), ('BAMAKO10', false));
    expect((coupon.details.customerLimit, coupon.details.totalLimit), (1, 50));

    answerWith({...common('PAUSED'), 'name': 'Ramadan', 'budget': 50000, 'promotions': 2, 'coupons': 1});
    final campaign = (await offers.list(OfferKind.campaign, page: 0, size: 20)).items.single as Campaign;
    expect(server.path, startsWith('/api/v1/vendor/campaigns'));
    expect((campaign.promotions, campaign.coupons, campaign.details.budget), (2, 1, 50000));
  });

  test('sends a new promotion, and changes one that exists', () async {
    server.nextResponse = {'id': 'new-id'};
    final created = await offers.save(
      testPromotion(
        locationIds: ['aci'],
        occasion: PromotionOccasion.feast,
        selection: const PromotionSelection(SelectionKind.groups, ['plats']),
        hours: const PromotionHours(weekdays: {5, 1}, from: 15 * 60, until: 17 * 60),
      ).details,
    );
    expect(created, 'new-id');
    expect((server.method, server.path), ('POST', '/api/v1/vendor/promotions'));
    final body = server.body as Map<String, dynamic>;
    expect(
      (body['name'], body['target'], body['kind'], body['value']),
      ('Midi à petit prix', 'FOOD', 'PERCENTAGE', 2000),
    );
    expect((body['scope'], body['audience'], body['perCustomerLimit']), ('LOCATIONS', 'EVERYONE', 1));
    expect(body['locationIds'], ['aci']);
    expect(body['validFrom'], endsWith('Z'));
    expect((body['occasion'], body['selection']), ('FEAST', 'GROUPS'));
    expect(body['itemIds'], ['plats']);
    expect(body['activeDays'], ['MONDAY', 'FRIDAY']);
    expect((body['activeFrom'], body['activeUntil']), ('15:00', '17:00'));

    server.nextResponse = {'id': 'midi'};
    await offers.save(testPromotion().details, id: 'midi');
    expect((server.method, server.path), ('PUT', '/api/v1/vendor/promotions/midi'));
    final always = server.body as Map<String, dynamic>;
    expect((always['scope'], always['selection']), ('BUSINESS', 'MENU'));
    expect(always.containsKey('activeDays'), isFalse);
  });

  test('asks what one dish would cost without saving anything', () async {
    server.nextResponse = {
      'example': {
        'dishName': 'Capitaine braisé',
        'price': 6500,
        'discount': 1300,
        'customerPays': 5200,
        'restaurantReceives': 5200,
      },
      'recentlyRaisedDishes': ['Yassa'],
    };

    final preview = await offers.preview(testPromotion().details);

    expect((server.method, server.path), ('POST', '/api/v1/vendor/promotions/preview'));
    expect((preview.example?.dishName, preview.example?.customerPays), ('Capitaine braisé', 5200));
    expect((preview.recentlyRaisedDishes.single, preview.canBePublished), ('Yassa', false));
  });

  test('sends a coupon and a campaign', () async {
    server.nextResponse = {'id': 'saved'};
    await offers.save(testCoupon().details);
    final coupon = server.body as Map<String, dynamic>;
    expect((coupon['code'], coupon['usageLimitPerCustomer'], coupon['listed']), ('BAMAKO10', 1, true));

    server.nextResponse = {'id': 'saved'};
    await offers.save(CampaignDetails(name: 'Ramadan', period: testPeriod, budget: 5000));
    expect((server.method, server.path), ('POST', '/api/v1/vendor/campaigns'));
    expect((server.body as Map<String, dynamic>)['budget'], 5000);
  });

  test('an action says where the offer now stands', () async {
    server.nextResponse = {'status': 'ACTIVE'};
    expect(await offers.act(OfferKind.coupon, 'bamako', OfferAction.submit), OfferStatus.active);
    expect((server.method, server.path), ('POST', '/api/v1/vendor/coupons/bamako/submit'));
  });

  test('a finished offer is removed from its own list', () async {
    await offers.remove(testCampaign());

    expect((server.method, server.path), ('DELETE', '/api/v1/vendor/campaigns/${testCampaign().record.id}'));
  });
}
