import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'booking_dto.dart';
import 'strings/booking_strings.dart';

class BookingDishStrip extends StatelessWidget {
  const BookingDishStrip({super.key, required this.booking});

  static const _visibleImages = 3;

  final BookingDto booking;

  @override
  Widget build(BuildContext context) {
    final total = booking.estimatedTotal.format(Localizations.localeOf(context).languageCode);
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.s),
      decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          for (final item in booking.items.take(_visibleImages))
            Padding(
              padding: const EdgeInsets.only(right: AmansiSpacing.xs),
              child: AmansiImageTile(url: item.imageUrl, size: 36, placeholder: AmansiIcons.restaurant),
            ),
          const SizedBox(width: AmansiSpacing.xs),
          Expanded(
            child: Text(
              '${BookingStrings.of(context).dishes(booking.dishCount)} · $total',
              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
