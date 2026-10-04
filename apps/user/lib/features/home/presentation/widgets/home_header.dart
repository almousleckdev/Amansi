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
    return ColoredBox(
      color: AmansiColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AmansiSpacing.m,
            AmansiSpacing.s,
            AmansiSpacing.m,
            AmansiSpacing.m,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AmansiTappable(
                      onTap: onLocationTap,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AmansiIcon(
                            AmansiIcons.locationOn,
                            color: Colors.white,
                          ),
                          const SizedBox(width: AmansiSpacing.xs),
                          Flexible(child: locationLabel),
                          const AmansiIcon(
                            AmansiIcons.chevronRight,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const AmansiIconButton(
                    icon: AmansiIcons.chat,
                    onPressed: null,
                    color: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: AmansiSpacing.s),
              AmansiSearchBar(
                hintText: l10n.searchRestaurantOrDishHint,
                readOnly: true,
                onTap: onSearchTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
