import 'referral_reward_dto.dart';
import 'referral_status.dart';

class ReferralItemDto {
  const ReferralItemDto({
    required this.id,
    required this.status,
    required this.attachedAt,
    this.friendFirstName,
    this.qualifiedAt,
    this.rewardedAt,
    this.reward,
  });

  factory ReferralItemDto.fromJson(Map<String, dynamic> json) => ReferralItemDto(
    id: json['id'] as String,
    friendFirstName: json['friendFirstName'] as String?,
    status: ReferralStatus.parse(json['status'] as String),
    attachedAt: DateTime.parse(json['attachedAt'] as String),
    qualifiedAt: json['qualifiedAt'] == null ? null : DateTime.parse(json['qualifiedAt'] as String),
    rewardedAt: json['rewardedAt'] == null ? null : DateTime.parse(json['rewardedAt'] as String),
    reward: ReferralRewardDto.tryFromJson(json['reward']),
  );

  final String id;
  final String? friendFirstName;
  final ReferralStatus status;
  final DateTime attachedAt;
  final DateTime? qualifiedAt;
  final DateTime? rewardedAt;
  final ReferralRewardDto? reward;
}
