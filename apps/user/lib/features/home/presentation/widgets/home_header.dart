import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.locationLabel,
    required this.onLocationTap,
    required this.onSearchTap,
  });

  final Widget locationLabel;
  final VoidCallback onLocationTap;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AmansiColors.primary, AmansiColors.primarySoft],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AmansiTappable(
                onTap: onLocationTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AmansiIcon(AmansiIcons.locationOn, color: Colors.white, size: 24),
                      const SizedBox(width: AmansiSpacing.s),
                      Flexible(child: locationLabel),
                      const SizedBox(width: AmansiSpacing.xs),
                      const AmansiIcon(AmansiIcons.chevronRight, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AmansiSpacing.s),
              AmansiSearchBar(
                hintText: l10n.searchRestaurantHint,
                readOnly: true,
                backgroundColor: AmansiColors.surface,
                onTap: onSearchTap,
                actionLabel: l10n.searchAction,
                onAction: onSearchTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
