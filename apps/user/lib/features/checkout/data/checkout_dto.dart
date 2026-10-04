import '../../../core/money/money_dto.dart';
import '../../addresses/data/address_dto.dart';

class CheckoutQuoteDto {
  const CheckoutQuoteDto({
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.total,
    required this.distanceMeters,
    required this.canOrder,
    this.cannotOrderReason,
  });

  factory CheckoutQuoteDto.fromJson(Map<String, dynamic> json) => CheckoutQuoteDto(
        subtotal: MoneyDto.fromJson(json['subtotal'] as Map<String, dynamic>),
        deliveryFee: MoneyDto.fromJson(json['deliveryFee'] as Map<String, dynamic>),
        serviceFee: MoneyDto.fromJson(json['commission'] as Map<String, dynamic>),
        total: MoneyDto.fromJson(json['total'] as Map<String, dynamic>),
        distanceMeters: (json['distanceMeters'] as num).toInt(),
        canOrder: json['canOrder'] as bool,
        cannotOrderReason: json['cannotOrderReason'] as String?,
      );

  final MoneyDto subtotal;
  final MoneyDto deliveryFee;
  final MoneyDto serviceFee;
  final MoneyDto total;
  final int distanceMeters;
  final bool canOrder;
  final String? cannotOrderReason;
}

class CheckoutRequestDto {
  const CheckoutRequestDto({required this.address, this.note});

  final AddressDto address;
  final String? note;

  Map<String, dynamic> toJson({MoneyDto? expectedTotal}) {
    final trimmedNote = note?.trim();
    return {
      'addressId': address.id,
      'recipientName': address.recipientName,
      'recipientPhone': address.recipientPhone,
      if (trimmedNote != null && trimmedNote.isNotEmpty) 'deliveryNote': trimmedNote,
      if (expectedTotal != null)
        'expectedTotal': {'amountMinorUnits': expectedTotal.amountMinorUnits, 'currency': expectedTotal.currency},
    };
  }
}
