import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ExploreBanner extends StatelessWidget {
  const ExploreBanner({super.key, required this.onAction});

  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.m - 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AmansiColors.primary, AmansiColors.primarySoft],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AmansiColors.surface.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    l10n.exploreBannerTag,
                    style: const TextStyle(
                      color: AmansiColors.surface,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.exploreBannerTitle,
                  style: const TextStyle(color: AmansiColors.surface, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.exploreBannerSubtitle,
                  style: TextStyle(color: AmansiColors.surface.withValues(alpha: 0.85), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.m),
          AmansiTappable(
            onTap: onAction,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: 8),
              decoration: BoxDecoration(
                color: AmansiColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AmansiColors.shimmerBase),
              ),
              child: Text(
                l10n.exploreBannerAction,
                style: const TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
