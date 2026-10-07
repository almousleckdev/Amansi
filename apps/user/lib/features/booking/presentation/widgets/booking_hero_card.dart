import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'booking_hero_point.dart';

class BookingHeroCard extends StatelessWidget {
  const BookingHeroCard({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.m + 4),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AmansiColors.shimmerBase),
        boxShadow: [
          BoxShadow(
            color: AmansiColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AmansiIconBadge(icon: AmansiIcons.calendar, size: 48),
              const SizedBox(width: AmansiSpacing.m - 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.bookingHeroTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      l10n.bookingHeroSubtitle,
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AmansiSpacing.m),
          BookingHeroPoint(label: l10n.bookingHeroPointConfirmed),
          const SizedBox(height: AmansiSpacing.s),
          BookingHeroPoint(label: l10n.bookingHeroPointFlexible),
          const SizedBox(height: AmansiSpacing.m + 4),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: l10n.bookingHeroAction, onPressed: onBook),
          ),
        ],
      ),
    );
  }
}
