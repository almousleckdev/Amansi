import 'dart:math';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_figures.dart';

class BookingOutcomesCard extends StatelessWidget {
  const BookingOutcomesCard({super.key, required this.figures});

  final BookingFigures figures;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final outcomes = [
      (l10n.arrivedBookingsLabel, figures.arrived),
      (l10n.cancelledBookingsLabel, figures.cancelled),
      (l10n.missedBookingsLabel, figures.missed),
    ];
    final highest = outcomes.map((outcome) => outcome.$2).fold(1, max);
    return AmansiSectionCard(
      title: l10n.bookingOutcomesTitle,
      child: Column(
        spacing: AmansiSpacing.m,
        children: [
          for (final (label, count) in outcomes)
            AmansiLabelledBar(label: label, value: '$count', fraction: count / highest),
        ],
      ),
    );
  }
}
