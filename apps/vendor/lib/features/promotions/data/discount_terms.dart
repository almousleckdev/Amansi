import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DiscountTerms {
  const DiscountTerms({required this.kind, required this.value, this.maxDiscount, this.minimumOrder});

  factory DiscountTerms.fromJson(Map<String, dynamic> json) => DiscountTerms(
    kind: DiscountKind.fromApi(json['kind'] as String),
    value: (json['value'] as num).toInt(),
    maxDiscount: (json['maxDiscount'] as num?)?.toInt(),
    minimumOrder: (json['minimumOrder'] as num?)?.toInt(),
  );

  static const _target = 'FOOD';

  final DiscountKind kind;
  final int value;
  final int? maxDiscount;
  final int? minimumOrder;

  Map<String, dynamic> toJson() => {
    'target': _target,
    'kind': kind.apiName,
    'value': value,
    'maxDiscount': maxDiscount,
    'minimumOrder': minimumOrder,
  };
}
