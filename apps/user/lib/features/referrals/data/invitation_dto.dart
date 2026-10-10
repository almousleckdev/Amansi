class InvitationDto {
  const InvitationDto({
    required this.id,
    required this.token,
    required this.link,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    required this.maxReferrals,
    required this.usedSlots,
    required this.remainingSlots,
  });

  factory InvitationDto.fromJson(Map<String, dynamic> json) => InvitationDto(
    id: json['id'] as String,
    token: json['token'] as String,
    link: json['link'] as String,
    status: json['status'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    expiresAt: DateTime.parse(json['expiresAt'] as String),
    maxReferrals: (json['maxReferrals'] as num).toInt(),
    usedSlots: (json['usedSlots'] as num).toInt(),
    remainingSlots: (json['remainingSlots'] as num).toInt(),
  );

  static InvitationDto? tryFromJson(Object? json) =>
      json == null ? null : InvitationDto.fromJson(json as Map<String, dynamic>);

  final String id;
  final String token;
  final String link;
  final String status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int maxReferrals;
  final int usedSlots;
  final int remainingSlots;

  bool get isFull => remainingSlots <= 0;
}
