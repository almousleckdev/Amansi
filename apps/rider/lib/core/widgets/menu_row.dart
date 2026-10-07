import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.badge,
    this.onTap,
    this.destructive = false,
  });

  static const _badgeSize = 44.0;

  final AmansiIconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final Widget? badge;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AmansiColors.danger : AmansiColors.primary;
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s + 2),
        child: Row(
          children: [
            AmansiIconBadge(icon: icon, size: _badgeSize, color: color),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: destructive ? color : AmansiColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
                  if (badge != null) ...[const SizedBox(height: AmansiSpacing.xs), badge!],
                ],
              ),
            ),
            if (trailingText != null)
              Padding(
                padding: const EdgeInsets.only(right: AmansiSpacing.xs),
                child: Text(trailingText!, style: const TextStyle(color: AmansiColors.textMuted)),
              ),
            if (onTap != null && !destructive)
              const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
          ],
        ),
      ),
    );
  }
}
