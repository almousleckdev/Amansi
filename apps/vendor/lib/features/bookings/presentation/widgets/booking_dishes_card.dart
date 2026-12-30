import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_line.dart';
import '../../../orders/presentation/widgets/order_line_row.dart';

class BookingDishesCard extends StatelessWidget {
  const BookingDishesCard({super.key, required this.booking});

  final BookingDto booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.bookingDishesTitle,
      subtitle: l10n.nothingPaidNotice,
      child: Column(
        children: [
          for (final item in booking.items)
            OrderLineRow(
              showPrice: true,
              showImage: true,
              line: OrderLine(
                productName: item.productName,
                imageUrl: item.imageUrl,
                options: item.optionNames,
                quantity: item.quantity,
                lineTotal: item.lineTotal,
              ),
            ),
          const AmansiDivider(spacing: AmansiSpacing.l),
          AmansiFactRow(label: l10n.estimatedTotalFact, value: booking.estimatedTotal.format(l10n.localeName)),
        ],
      ),
    );
  }
}
