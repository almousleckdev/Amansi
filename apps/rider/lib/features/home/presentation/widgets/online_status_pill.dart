import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class OnlineStatusPill extends StatelessWidget {
  const OnlineStatusPill({super.key, required this.online, required this.busy, required this.onPressed});

  static const _height = 44.0;
  static const _dotSize = 22.0;
  static const _onlineDot = Color(0xFF7DF0B6);

  final bool online;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = online ? l10n.statusOnline : l10n.statusOffline;
    final action = online ? l10n.goOfflineAction : l10n.goOnlineAction;
    return Semantics(
      button: true,
      toggled: online,
      label: label,
      hint: action,
      excludeSemantics: true,
      child: AmansiTappable(
        onTap: busy ? null : onPressed,
        child: Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + AmansiSpacing.xs),
          decoration: BoxDecoration(
            color: online ? AmansiColors.primary : AmansiColors.surface,
            borderRadius: BorderRadius.circular(_height / 2),
            border: online ? null : Border.all(color: AmansiColors.shimmerBase),
            boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 10, offset: Offset(0, 3))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _dotSize,
                height: _dotSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (online ? _onlineDot : AmansiColors.textMuted).withValues(alpha: 0.35),
                ),
                child: Container(
                  width: _dotSize / 2,
                  height: _dotSize / 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: online ? _onlineDot : AmansiColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: AmansiSpacing.s),
              Text(
                label,
                style: TextStyle(
                  color: online ? AmansiColors.surface : AmansiColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
