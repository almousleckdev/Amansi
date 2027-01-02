import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DiscountLineDto {
  const DiscountLineDto({required this.label, required this.target, required this.amount, this.source = 'PROMOTION'});

  factory DiscountLineDto.fromJson(Map<String, dynamic> json) => DiscountLineDto(
    source: (json['source'] as String?) ?? 'PROMOTION',
    label: json['label'] as String,
    target: json['target'] as String,
    amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
  );

  final String source;
  final String label;
  final String target;
  final MoneyDto amount;

  bool get isCoupon => source == 'COUPON';

  bool get isLoyaltyGift => source == 'LOYALTY';
}
