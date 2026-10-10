import 'invitation_dto.dart';
import 'invitation_limits_dto.dart';
import 'reward_preview_dto.dart';

class InvitationOverviewDto {
  const InvitationOverviewDto({
    required this.unlocked,
    required this.limits,
    this.invitation,
    this.nextInvitationAt,
    this.inviterReward,
    this.inviteeReward,
  });

  factory InvitationOverviewDto.fromJson(Map<String, dynamic> json) => InvitationOverviewDto(
    unlocked: json['unlocked'] as bool,
    invitation: InvitationDto.tryFromJson(json['invitation']),
    nextInvitationAt: json['nextInvitationAt'] == null ? null : DateTime.parse(json['nextInvitationAt'] as String),
    limits: InvitationLimitsDto.fromJson(json['limits'] as Map<String, dynamic>),
    inviterReward: RewardPreviewDto.tryFromJson(json['inviterReward']),
    inviteeReward: RewardPreviewDto.tryFromJson(json['inviteeReward']),
  );

  final bool unlocked;
  final InvitationDto? invitation;
  final DateTime? nextInvitationAt;
  final InvitationLimitsDto limits;
  final RewardPreviewDto? inviterReward;
  final RewardPreviewDto? inviteeReward;

  bool get canCreate => unlocked && invitation == null && nextInvitationAt == null;
}
