import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class BookingOccasionSection extends StatelessWidget {
  const BookingOccasionSection({super.key, required this.occasion, required this.onChanged});

  final Occasion occasion;
  final ValueChanged<Occasion> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.bookingOccasionLabel,
      child: Wrap(
        spacing: AmansiSpacing.s,
        runSpacing: AmansiSpacing.s,
        children: [
          for (final option in Occasion.values)
            AmansiChip(
              label: BookingStrings.of(context).occasion(option),
              selected: option == occasion,
              onPressed: () => onChanged(option),
            ),
        ],
      ),
    );
  }
}
