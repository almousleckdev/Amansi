import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

class ExtraOfferDraft {
  ExtraOfferDraft([ExtraOffer? saved])
    : id = saved?.id,
      name = TextEditingController(text: saved?.name),
      price = TextEditingController(text: _priceOf(saved)),
      daysAhead = saved?.daysAhead ?? 0;

  final String? id;
  final TextEditingController name;
  final TextEditingController price;
  int daysAhead;

  static String _priceOf(ExtraOffer? saved) {
    final amount = saved?.price.amountMinorUnits ?? 0;
    return amount == 0 ? '' : '$amount';
  }

  ExtraOffer get offer => ExtraOffer(
    id: id,
    name: name.text.trim(),
    price: MoneyDto(amountMinorUnits: int.tryParse(price.text) ?? 0, currency: 'XOF'),
    daysAhead: daysAhead,
  );

  void dispose() {
    name.dispose();
    price.dispose();
  }
}
