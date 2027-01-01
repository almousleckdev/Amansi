import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'booking_item_dto.dart';

class BookingDishLine extends StatelessWidget {
  const BookingDishLine({super.key, required this.item});

  final BookingItemDto item;

  @override
  Widget build(BuildContext context) => AmansiDishLine(
    quantity: '${item.quantity} ×',
    name: item.productName,
    options: item.optionNames,
    price: item.lineTotal.format(Localizations.localeOf(context).languageCode),
    imageUrl: item.imageUrl,
    showImage: true,
  );
}
