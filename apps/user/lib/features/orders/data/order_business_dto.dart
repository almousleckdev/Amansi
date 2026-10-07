
class OrderBusinessDto {
  const OrderBusinessDto({required this.id, required this.displayName, this.logoUrl});

  factory OrderBusinessDto.fromJson(Map<String, dynamic> json) => OrderBusinessDto(
    id: json['id'] as String,
    displayName: json['displayName'] as String,
    logoUrl: json['logoUrl'] as String?,
  );

  final String id;
  final String displayName;
  final String? logoUrl;
}
