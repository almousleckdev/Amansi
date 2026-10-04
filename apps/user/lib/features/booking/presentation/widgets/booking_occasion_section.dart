import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_dtos.dart';
import '../occasion_label.dart';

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
              label: occasionLabel(l10n, option),
              selected: option == occasion,
              onPressed: () => onChanged(option),
            ),
        ],
      ),
    );
  }
}
