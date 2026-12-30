import 'package:flutter/widgets.dart';

import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_count_badge.dart';

class AmansiFeatureTile extends StatelessWidget {
  const AmansiFeatureTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AmansiColors.primary,
    this.badgeCount = 0,
  });

  final AmansiIconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final int badgeCount;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AmansiIcon(icon, color: color, size: 26),
            if (badgeCount > 0) Positioned(top: -6, left: 16, child: AmansiCountBadge(count: badgeCount)),
          ],
        ),
        const SizedBox(height: AmansiSpacing.xs),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: color == AmansiColors.primary ? null : color),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}
