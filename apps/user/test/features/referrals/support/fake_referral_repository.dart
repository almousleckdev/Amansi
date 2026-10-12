import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/referrals/data/attach_result_dto.dart';
import 'package:user_app/features/referrals/data/invitation_dto.dart';
import 'package:user_app/features/referrals/data/invitation_limits_dto.dart';
import 'package:user_app/features/referrals/data/invitation_overview_dto.dart';
import 'package:user_app/features/referrals/data/referral_item_dto.dart';
import 'package:user_app/features/referrals/data/referral_repository.dart';
import 'package:user_app/features/referrals/data/referral_reward_dto.dart';
import 'package:user_app/features/referrals/data/referral_status.dart';
import 'package:user_app/features/referrals/data/referrals_page_dto.dart';
import 'package:user_app/features/referrals/data/referred_by_dto.dart';
import 'package:user_app/features/referrals/data/reward_preview_dto.dart';
import 'package:user_app/features/referrals/data/reward_state.dart';

final DateTime referralNow = DateTime.utc(2026, 10, 10, 12);
const String sampleToken = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUV0123';

const RewardPreviewDto inviterPreview = RewardPreviewDto(
  kind: 'FIXED',
  value: 1000,
  validDays: 30,
  minimumOrderMinorUnits: 3000,
);
const RewardPreviewDto inviteePreview = RewardPreviewDto(
  kind: 'FIXED',
  value: 500,
  validDays: 14,
  minimumOrderMinorUnits: 2000,
);

InvitationDto invitation({int used = 0, int max = 5, Duration expiresIn = const Duration(days: 14, hours: 3)}) =>
    InvitationDto(
      id: 'inv-1',
      token: sampleToken,
      link: 'https://naddinaexpress.com/r/$sampleToken',
      status: 'ACTIVE',
      createdAt: referralNow.subtract(const Duration(days: 1)),
      expiresAt: referralNow.add(expiresIn),
      maxReferrals: max,
      usedSlots: used,
      remainingSlots: max - used,
    );

InvitationOverviewDto overviewOf({
  bool unlocked = true,
  InvitationDto? invitationDto,
  DateTime? nextInvitationAt,
  RewardPreviewDto? inviter = inviterPreview,
  RewardPreviewDto? invitee = inviteePreview,
}) => InvitationOverviewDto(
  unlocked: unlocked,
  invitation: invitationDto,
  nextInvitationAt: nextInvitationAt,
  limits: const InvitationLimitsDto(maxReferrals: 5, validityDays: 15, cooldownDays: 15),
  inviterReward: inviter,
  inviteeReward: invitee,
);

ReferralRewardDto reward({
  String id = 'r-1',
  String side = 'INVITER',
  String code = 'RFAB12CD34',
  RewardState state = RewardState.available,
  int value = 1000,
}) => ReferralRewardDto(
  id: id,
  referralId: 'ref-1',
  side: side,
  code: code,
  state: state,
  kind: 'FIXED',
  value: value,
  minimumOrderMinorUnits: 3000,
  validUntil: referralNow.add(const Duration(days: 30)),
  issuedAt: referralNow,
);

ReferralItemDto friend({String id = 'f-1', String? name = 'Moussa', ReferralStatus status = ReferralStatus.pending}) =>
    ReferralItemDto(
      id: id,
      friendFirstName: name,
      status: status,
      attachedAt: referralNow.subtract(const Duration(days: 2)),
    );

class FakeReferralRepository implements ReferralRepository {
  InvitationOverviewDto overviewData = overviewOf();
  InvitationDto? created;
  ApiException? overviewFailure;
  ApiException? createFailure;
  ApiException? attachFailure;
  AttachResultDto attachResult = const AttachResultDto(
    referralId: 'ref-9',
    status: ReferralStatus.pending,
    inviterFirstName: 'Awa',
    inviteeReward: inviteePreview,
  );
  List<ReferralItemDto> friends = [];
  int historyPageSize = 20;
  List<ReferralRewardDto> rewardsData = [];
  ReferredByDto? referredByData;
  final List<String> calls = [];
  final List<String> attachedTokens = [];

  @override
  Future<InvitationOverviewDto> overview() async {
    calls.add('overview');
    if (overviewFailure != null) throw overviewFailure!;
    return overviewData;
  }

  @override
  Future<InvitationDto> createInvitation() async {
    calls.add('create');
    if (createFailure != null) throw createFailure!;
    final made = created ?? invitation();
    overviewData = overviewOf(invitationDto: made);
    return made;
  }

  @override
  Future<AttachResultDto> attach(String token) async {
    calls.add('attach');
    attachedTokens.add(token);
    if (attachFailure != null) throw attachFailure!;
    return attachResult;
  }

  @override
  Future<ReferralsPageDto> history({required int page}) async {
    calls.add('history:$page');
    final slice = friends.skip(page * historyPageSize).take(historyPageSize).toList();
    return ReferralsPageDto(items: slice, page: page, size: historyPageSize, total: friends.length);
  }

  @override
  Future<List<ReferralRewardDto>> rewards() async {
    calls.add('rewards');
    return rewardsData;
  }

  @override
  Future<ReferredByDto?> referredBy() async {
    calls.add('referredBy');
    return referredByData;
  }
}

ApiException referralRefusal(String code) =>
    ApiException(kind: ApiErrorKind.domainRuleViolated, code: code, detail: 'refused');
