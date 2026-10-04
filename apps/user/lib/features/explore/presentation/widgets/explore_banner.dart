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
      padding: const EdgeInsets.all(AmansiSpacing.l),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AmansiColors.primary, AmansiColors.primarySoft],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s, vertical: AmansiSpacing.xs),
            decoration: BoxDecoration(
              color: AmansiColors.surface.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              l10n.exploreBannerTag,
              style: const TextStyle(color: AmansiColors.surface, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6),
            ),
          ),
          const SizedBox(height: AmansiSpacing.s),
          Text(
            l10n.exploreBannerTitle,
            style: const TextStyle(color: AmansiColors.surface, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            l10n.exploreBannerSubtitle,
            style: TextStyle(color: AmansiColors.surface.withValues(alpha: 0.85), fontSize: 14),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiTappable(
            onTap: onAction,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.l, vertical: AmansiSpacing.s + AmansiSpacing.xs),
              decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(22)),
              child: Text(
                l10n.exploreBannerAction,
                style: const TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
