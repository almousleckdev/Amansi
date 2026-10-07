class RejectedCodeDto {
  const RejectedCodeDto({required this.code, required this.reason});

  factory RejectedCodeDto.fromJson(Map<String, dynamic> json) =>
      RejectedCodeDto(code: json['code'] as String, reason: json['reason'] as String);

  final String code;
  final String reason;
}
