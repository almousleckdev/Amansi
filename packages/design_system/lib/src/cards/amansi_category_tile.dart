import 'package:flutter/widgets.dart';
import '../adaptive/amansi_tappable.dart';
import '../tokens/amansi_colors.dart';

class AmansiCategoryTile extends StatelessWidget {
  const AmansiCategoryTile({super.key, required this.glyph, required this.label, this.logoUrl, this.onTap, this.tint});

  static const tileSize = 56.0;

  static const pastels = [
    Color(0xFFFFF3D6),
    Color(0xFFFFE4EA),
    Color(0xFFE3F0FF),
    Color(0xFFE1F7E7),
    Color(0xFFD9F7F3),
    Color(0xFFFFE9E5),
    Color(0xFFFFEFCF),
    Color(0xFFFCE7F3),
  ];

  static Color pastelAt(int index) => pastels[index % pastels.length];

  final IconData glyph;
  final String label;
  final String? logoUrl;
  final VoidCallback? onTap;
  final Color? tint;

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
                color: tint ?? AmansiColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
              ),
              clipBehavior: Clip.antiAlias,
              child: logoUrl == null
                  ? Icon(glyph, color: AmansiColors.primary, size: 26)
                  : Padding(
                      padding: const EdgeInsets.all(6),
                      child: Image.network(
                        logoUrl!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(glyph, color: AmansiColors.primary, size: 26),
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textPrimary),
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
