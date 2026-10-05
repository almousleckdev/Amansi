import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class OnlineStatusPill extends StatelessWidget {
  const OnlineStatusPill({super.key, required this.online, required this.busy, required this.onPressed});

  static const _height = 34.0;
  static const _dotSize = 8.0;

  final bool online;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = online ? AmansiColors.success : AmansiColors.textMuted;
    final label = online ? l10n.statusOnline : l10n.statusOffline;
    return Semantics(
      button: true,
      toggled: online,
      label: label,
      hint: online ? l10n.goOfflineAction : l10n.goOnlineAction,
      excludeSemantics: true,
      child: AmansiTappable(
        onTap: busy ? null : onPressed,
        child: Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + AmansiSpacing.xs),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(_height / 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _dotSize,
                height: _dotSize,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
              const SizedBox(width: AmansiSpacing.s),
              Text(
                label,
                style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
