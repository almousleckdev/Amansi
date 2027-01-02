import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../core/money/discount_line_dto.dart';
import 'checkout_gift_dto.dart';
import 'rejected_code_dto.dart';

class CheckoutQuoteDto {
  const CheckoutQuoteDto({
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.total,
    required this.distanceMeters,
    required this.canOrder,
    this.cannotOrderReason,
    this.minimumOrder,
    this.discount = const MoneyDto(amountMinorUnits: 0, currency: 'XOF'),
    this.discounts = const [],
    this.rejectedCodes = const [],
    this.gift,
  });

  factory CheckoutQuoteDto.fromJson(Map<String, dynamic> json) => CheckoutQuoteDto(
    subtotal: MoneyDto.fromJson(json['subtotal'] as Map<String, dynamic>),
    deliveryFee: MoneyDto.fromJson(json['deliveryFee'] as Map<String, dynamic>),
    serviceFee: MoneyDto.fromJson(json['commission'] as Map<String, dynamic>),
    total: MoneyDto.fromJson(json['total'] as Map<String, dynamic>),
    distanceMeters: (json['distanceMeters'] as num).toInt(),
    canOrder: json['canOrder'] as bool,
    cannotOrderReason: json['cannotOrderReason'] as String?,
    minimumOrder: json['minimumOrder'] == null ? null : MoneyDto.fromJson(json['minimumOrder'] as Map<String, dynamic>),
    discount: json['discount'] == null
        ? MoneyDto.zero('XOF')
        : MoneyDto.fromJson(json['discount'] as Map<String, dynamic>),
    discounts: ((json['discounts'] as List?) ?? const [])
        .map((line) => DiscountLineDto.fromJson(line as Map<String, dynamic>))
        .toList(),
    rejectedCodes: ((json['rejectedCodes'] as List?) ?? const [])
        .map((code) => RejectedCodeDto.fromJson(code as Map<String, dynamic>))
        .toList(),
    gift: json['gift'] == null ? null : CheckoutGiftDto.fromJson(json['gift'] as Map<String, dynamic>),
  );

  final MoneyDto subtotal;
  final MoneyDto deliveryFee;
  final MoneyDto serviceFee;
  final MoneyDto total;
  final int distanceMeters;
  final bool canOrder;
  final String? cannotOrderReason;
  final MoneyDto? minimumOrder;
  final MoneyDto discount;
  final List<DiscountLineDto> discounts;
  final List<RejectedCodeDto> rejectedCodes;
  final CheckoutGiftDto? gift;

  String? get couponCode => discounts.where((line) => line.isCoupon).firstOrNull?.label;
}
