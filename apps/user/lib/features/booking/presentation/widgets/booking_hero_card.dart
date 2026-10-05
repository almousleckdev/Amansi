import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class BookingHeroCard extends StatelessWidget {
  const BookingHeroCard({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.l),
      decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AmansiColors.surface.withValues(alpha: 0.14),
            ),
            child: const Center(child: AmansiIcon(AmansiIcons.calendar, color: AmansiColors.surface, size: 24)),
          ),
          const SizedBox(height: AmansiSpacing.m),
          Text(
            l10n.bookingHeroTitle,
            style: const TextStyle(color: AmansiColors.surface, fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            l10n.bookingHeroSubtitle,
            style: TextStyle(color: AmansiColors.surface.withValues(alpha: 0.8), height: 1.4),
          ),
          const SizedBox(height: AmansiSpacing.l),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              label: l10n.bookingHeroAction,
              backgroundColor: AmansiColors.surface,
              foregroundColor: AmansiColors.primary,
              onPressed: onBook,
            ),
          ),
        ],
      ),
    );
  }
}
