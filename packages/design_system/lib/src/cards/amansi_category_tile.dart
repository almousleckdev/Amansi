import 'package:flutter/widgets.dart';
import '../adaptive/amansi_tappable.dart';
import '../tokens/amansi_colors.dart';

class AmansiCategoryTile extends StatelessWidget {
  const AmansiCategoryTile({super.key, required this.glyph, required this.label, this.onTap});

  static const tileSize = 48.0;

  final IconData glyph;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: tileSize,
              height: tileSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AmansiColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(glyph, color: AmansiColors.primary, size: 26),
            ),
            const SizedBox(height: 5),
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
