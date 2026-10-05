class SupportContactsDto {
  const SupportContactsDto({required this.supportPhone, required this.emergencyPhone});

  factory SupportContactsDto.fromJson(Map<String, dynamic> json) => SupportContactsDto(
    supportPhone: json['supportPhone'] as String?,
    emergencyPhone: json['emergencyPhone'] as String?,
  );

  final String? supportPhone;
  final String? emergencyPhone;
}
