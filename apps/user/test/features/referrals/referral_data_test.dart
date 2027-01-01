import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/referrals/data/invitation_overview_dto.dart';
import 'package:user_app/features/referrals/data/referral_repository.dart';
import 'package:user_app/features/referrals/data/referral_status.dart';
import 'package:user_app/features/promotions/data/personal_coupon_state.dart';

Map<String, dynamic> _invitationJson() => {
  'id': 'inv-1',
  'token': 'tok',
  'link': 'https://naddinaexpress.com/r/tok',
  'status': 'ACTIVE',
  'createdAt': '2026-10-10T12:00:00Z',
  'expiresAt': '2026-10-25T12:00:00Z',
  'maxReferrals': 5,
  'usedSlots': 2,
  'remainingSlots': 3,
};

void main() {
  group('InvitationOverviewDto', () {
    test('reads an overview with an invitation and the configured rewards', () {
      final dto = InvitationOverviewDto.fromJson({
        'unlocked': true,
        'invitation': _invitationJson(),
        'nextInvitationAt': null,
        'limits': {'maxReferrals': 5, 'validityDays': 15, 'cooldownDays': 15},
        'inviterReward': {'kind': 'PERCENTAGE', 'value': 1500, 'maxDiscountMinorUnits': 2000, 'validDays': 30},
        'inviteeReward': null,
      });

      expect(dto.unlocked, isTrue);
      expect(dto.invitation!.remainingSlots, 3);
      expect(dto.invitation!.isFull, isFalse);
      expect(dto.limits.validityDays, 15);
      expect(dto.inviterReward!.isPercentage, isTrue);
      expect(dto.inviterReward!.maxDiscountMinorUnits, 2000);
      expect(dto.inviteeReward, isNull);
      expect(dto.canCreate, isFalse);
    });

    test('a customer who can create has an unlock, no invitation and no waiting date', () {
      final dto = InvitationOverviewDto.fromJson({
        'unlocked': true,
        'invitation': null,
        'nextInvitationAt': null,
        'limits': {'maxReferrals': 5, 'validityDays': 15, 'cooldownDays': 15},
      });

      expect(dto.canCreate, isTrue);
    });

    test('a customer who must wait or is not unlocked cannot create', () {
      final waiting = InvitationOverviewDto.fromJson({
        'unlocked': true,
        'nextInvitationAt': '2026-10-20T12:00:00Z',
        'limits': {'maxReferrals': 5, 'validityDays': 15, 'cooldownDays': 15},
      });
      final locked = InvitationOverviewDto.fromJson({
        'unlocked': false,
        'limits': {'maxReferrals': 5, 'validityDays': 15, 'cooldownDays': 15},
      });

      expect(waiting.canCreate, isFalse);
      expect(waiting.nextInvitationAt, DateTime.utc(2026, 10, 20, 12));
      expect(locked.canCreate, isFalse);
    });
  });

  test('referral and reward states are read from their API values', () {
    expect(ReferralStatus.parse('REWARDED'), ReferralStatus.rewarded);
    expect(ReferralStatus.parse('REGISTERED'), ReferralStatus.registered);
    expect(ReferralStatus.parse('SOMETHING_NEW'), ReferralStatus.pending);
    expect(PersonalCouponState.parse('USED'), PersonalCouponState.used);
    expect(PersonalCouponState.parse(null), PersonalCouponState.expired);
  });

  group('ReferralRepository', () {
    late RecordingHttpAdapter http;
    late ReferralRepository repository;

    setUp(() {
      http = RecordingHttpAdapter();
      repository = ReferralRepository(http.client);
    });

    test('reads the overview', () async {
      http.nextResponse = {
        'unlocked': false,
        'limits': {'maxReferrals': 5, 'validityDays': 15, 'cooldownDays': 15},
      };

      final dto = await repository.overview();

      expect((http.method, http.path), ('GET', '/api/v1/customer/referrals/invitation'));
      expect(dto.unlocked, isFalse);
    });

    test('creates an invitation with a POST and no customer identifier', () async {
      http.nextResponse = _invitationJson();

      final dto = await repository.createInvitation();

      expect((http.method, http.path), ('POST', '/api/v1/customer/referrals/invitation'));
      expect(http.body, isNull);
      expect(dto.token, 'tok');
    });

    test('sends only the token when attaching', () async {
      http.nextResponse = {
        'referralId': 'ref-1',
        'status': 'PENDING',
        'inviterFirstName': 'Awa',
        'inviteeReward': null,
      };

      final dto = await repository.attach('the-token');

      expect((http.method, http.path), ('POST', '/api/v1/customer/referrals/attach'));
      expect(http.body, {'token': 'the-token'});
      expect(dto.inviterFirstName, 'Awa');
      expect(dto.status, ReferralStatus.pending);
    });

    test('asks for a page of the history', () async {
      http.nextResponse = {
        'items': [
          {
            'id': 'f-1',
            'friendFirstName': 'Moussa',
            'status': 'REWARDED',
            'attachedAt': '2026-10-08T12:00:00Z',
            'qualifiedAt': '2026-10-09T12:00:00Z',
            'rewardedAt': '2026-10-09T12:00:00Z',
            'reward': null,
          },
        ],
        'page': 1,
        'size': 20,
        'total': 21,
      };

      final page = await repository.history(page: 1);

      expect(http.queryParameters, {'page': 1, 'size': 20});
      expect(page.items.single.status, ReferralStatus.rewarded);
      expect(page.hasMore, isFalse);
    });

    test('reads the rewards', () async {
      http.nextResponse = [
        {
          'id': 'r-1',
          'referralId': 'ref-1',
          'side': 'INVITER',
          'code': 'RFAB12CD34',
          'state': 'AVAILABLE',
          'kind': 'FIXED',
          'value': 1000,
          'minimumOrderMinorUnits': 3000,
          'validUntil': '2026-11-10T12:00:00Z',
          'issuedAt': '2026-10-10T12:00:00Z',
        },
      ];

      final rewards = await repository.rewards();

      expect(http.path, '/api/v1/customer/referrals/rewards');
      expect(rewards.single.code, 'RFAB12CD34');
      expect(rewards.single.state, PersonalCouponState.available);
      expect(rewards.single.earnedAsInviter, isTrue);
    });

    test('a customer who was not referred has no referral', () async {
      http.statusCode = 204;
      http.nextResponse = null;

      expect(await repository.referredBy(), isNull);
      expect(http.path, '/api/v1/customer/referrals/me');
    });

    test('a referred customer sees who invited them', () async {
      http.nextResponse = {
        'referralId': 'ref-1',
        'status': 'PENDING',
        'inviterFirstName': 'Awa',
        'attachedAt': '2026-10-10T12:00:00Z',
        'inviteeReward': {'kind': 'FIXED', 'value': 500, 'validDays': 14},
        'myReward': null,
      };

      final dto = await repository.referredBy();

      expect(dto!.inviterFirstName, 'Awa');
      expect(dto.inviteeReward!.value, 500);
      expect(dto.myReward, isNull);
    });
  });
}
