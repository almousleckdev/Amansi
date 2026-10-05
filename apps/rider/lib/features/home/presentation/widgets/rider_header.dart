import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/generated/app_localizations.dart';

class RiderHeader extends StatelessWidget {
  const RiderHeader({super.key});

  static const logoAsset = 'assets/logo/elephant.png';
  static const _logoHeight = 64.0;
  static const _bottomRoom = 28.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AmansiColors.primary,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.l, AmansiSpacing.m, AmansiSpacing.l, _bottomRoom),
            child: Row(
              children: [
                ColorFiltered(
                  colorFilter: const ColorFilter.mode(AmansiColors.surface, BlendMode.srcIn),
                  child: Image.asset(logoAsset, height: _logoHeight),
                ),
                const SizedBox(width: AmansiSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appName,
                        style: const TextStyle(
                          color: AmansiColors.surface,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        l10n.riderTagline,
                        style: TextStyle(
                          color: AmansiColors.surface.withValues(alpha: 0.85),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
