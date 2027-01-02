import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'checkout_gift_state.dart';

class CheckoutGiftDto {
  const CheckoutGiftDto({required this.dishName, required this.state, this.missingFood});

  factory CheckoutGiftDto.fromJson(Map<String, dynamic> json) => CheckoutGiftDto(
    dishName: json['dishName'] as String,
    state: CheckoutGiftState.tryParse(json['state'] as String),
    missingFood: json['missingFood'] == null ? null : MoneyDto.fromJson(json['missingFood'] as Map<String, dynamic>),
  );

  final String dishName;
  final CheckoutGiftState? state;
  final MoneyDto? missingFood;
}
