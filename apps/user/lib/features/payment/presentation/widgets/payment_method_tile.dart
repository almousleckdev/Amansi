import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.enabled,
    this.badge,
    this.onTap,
  });

  final AmansiIconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool enabled;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final muted = enabled ? AmansiColors.textPrimary : AmansiColors.textMuted;
    return Semantics(
      selected: selected,
      enabled: enabled,
      button: true,
      child: AmansiTappable(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              AmansiIconBadge(icon: icon, color: enabled ? AmansiColors.primary : AmansiColors.textMuted),
              const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: muted)),
                    if (subtitle != null)
                      Text(subtitle!, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
              if (badge != null)
                Text(badge!, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13))
              else
                _Mark(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AmansiColors.primary : Colors.transparent,
        border: Border.all(color: selected ? AmansiColors.primary : AmansiColors.shimmerBase, width: 1.5),
      ),
      child: selected ? const AmansiIcon(AmansiIcons.check, size: 16, color: AmansiColors.surface) : null,
    );
  }
}
