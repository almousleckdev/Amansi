import 'package:flutter/widgets.dart';
import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiCategoryTile extends StatelessWidget {
  const AmansiCategoryTile({super.key, required this.icon, required this.label, this.onTap});

  final AmansiIconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AmansiColors.surfaceMuted, shape: BoxShape.circle),
              child: AmansiIcon(icon, color: AmansiColors.primary),
            ),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
