import 'package:flutter/widgets.dart';

import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiFeatureTile extends StatelessWidget {
  const AmansiFeatureTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AmansiColors.primary,
  });

  final AmansiIconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AmansiIcon(icon, color: color, size: 26),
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
