import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class ActivePromotionDto {
  const ActivePromotionDto({
    required this.id,
    required this.name,
    required this.target,
    required this.kind,
    required this.value,
    required this.newCustomersOnly,
    this.validUntil,
    this.description,
    this.minimumOrder,
  });

  factory ActivePromotionDto.fromJson(Map<String, dynamic> json) => ActivePromotionDto(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    target: json['target'] as String,
    kind: DiscountKind.fromApi(json['kind'] as String),
    value: (json['value'] as num).toInt(),
    minimumOrder: (json['minimumOrder'] as num?)?.toInt(),
    newCustomersOnly: json['newCustomersOnly'] as bool,
    validUntil: json['validUntil'] == null ? null : DateTime.parse(json['validUntil'] as String),
  );

  final String id;
  final String name;
  final String? description;
  final String target;
  final DiscountKind kind;
  final int value;
  final int? minimumOrder;
  final bool newCustomersOnly;
  final DateTime? validUntil;

  bool get isPercentage => kind == DiscountKind.percentage;

  bool get isFreeDelivery => target == 'DELIVERY_FEE' && isPercentage && value == 10000;
}
