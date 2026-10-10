import 'referral_status.dart';
import 'reward_preview_dto.dart';

class AttachResultDto {
  const AttachResultDto({required this.referralId, required this.status, this.inviterFirstName, this.inviteeReward});

  factory AttachResultDto.fromJson(Map<String, dynamic> json) => AttachResultDto(
    referralId: json['referralId'] as String,
    status: ReferralStatus.parse(json['status'] as String),
    inviterFirstName: json['inviterFirstName'] as String?,
    inviteeReward: RewardPreviewDto.tryFromJson(json['inviteeReward']),
  );

  final String referralId;
  final ReferralStatus status;
  final String? inviterFirstName;
  final RewardPreviewDto? inviteeReward;
}
