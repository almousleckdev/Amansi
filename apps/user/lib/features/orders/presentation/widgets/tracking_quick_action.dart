import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class TrackingQuickAction extends StatelessWidget {
  const TrackingQuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.unreadCount = 0,
  });

  final AmansiIconData icon;
  final String label;
  final VoidCallback? onTap;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? AmansiColors.shimmerBase : AmansiColors.primary;
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s, horizontal: AmansiSpacing.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmansiBadged(
              count: unreadCount,
              child: AmansiIcon(icon, size: 22, color: color),
            ),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
