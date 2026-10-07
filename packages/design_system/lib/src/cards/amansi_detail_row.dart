import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_icon_badge.dart';

class AmansiDetailRow extends StatelessWidget {
  const AmansiDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
    this.valueColor = AmansiColors.textPrimary,
  });

  final AmansiIconData icon;
  final String label;
  final String value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
        child: Row(
          children: [
            AmansiIconBadge(icon: icon),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(value, style: TextStyle(color: valueColor, fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: AmansiSpacing.s), trailing!],
          ],
        ),
      ),
    );
  }
}
