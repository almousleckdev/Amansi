import 'referral_reward_dto.dart';
import 'referral_status.dart';
import 'reward_preview_dto.dart';

class ReferredByDto {
  const ReferredByDto({
    required this.referralId,
    required this.status,
    required this.attachedAt,
    this.inviterFirstName,
    this.inviteeReward,
    this.myReward,
  });

  factory ReferredByDto.fromJson(Map<String, dynamic> json) => ReferredByDto(
    referralId: json['referralId'] as String,
    status: ReferralStatus.parse(json['status'] as String),
    inviterFirstName: json['inviterFirstName'] as String?,
    attachedAt: DateTime.parse(json['attachedAt'] as String),
    inviteeReward: RewardPreviewDto.tryFromJson(json['inviteeReward']),
    myReward: ReferralRewardDto.tryFromJson(json['myReward']),
  );

  final String referralId;
  final ReferralStatus status;
  final String? inviterFirstName;
  final DateTime attachedAt;
  final RewardPreviewDto? inviteeReward;
  final ReferralRewardDto? myReward;
}
