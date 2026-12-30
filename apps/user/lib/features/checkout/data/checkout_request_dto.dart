import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../addresses/data/address_dto.dart';

class CheckoutRequestDto {
  const CheckoutRequestDto({required this.address, this.note, this.couponCodes = const []});

  final AddressDto address;
  final String? note;
  final List<String> couponCodes;

  Map<String, dynamic> toJson({MoneyDto? expectedTotal}) {
    final trimmedNote = note?.trim();
    return {
      'addressId': address.id,
      'recipientName': address.recipientName,
      'recipientPhone': address.recipientPhone,
      if (trimmedNote != null && trimmedNote.isNotEmpty) 'deliveryNote': trimmedNote,
      if (couponCodes.isNotEmpty) 'couponCodes': couponCodes,
      if (expectedTotal != null)
        'expectedTotal': {'amountMinorUnits': expectedTotal.amountMinorUnits, 'currency': expectedTotal.currency},
    };
  }
}
