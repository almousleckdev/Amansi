class PayoutAccountDto {
  const PayoutAccountDto({required this.provider, required this.accountReference, required this.updatedAt});

  factory PayoutAccountDto.fromJson(Map<String, dynamic> json) => PayoutAccountDto(
    provider: json['provider'] as String,
    accountReference: json['accountReference'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  final String provider;
  final String accountReference;
  final DateTime updatedAt;
}
