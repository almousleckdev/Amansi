import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_feature_tile.dart';

class AmansiFeatureSection extends StatelessWidget {
  const AmansiFeatureSection({super.key, required this.title, required this.tiles});

  static const _columns = 4;

  final String title;
  final List<AmansiFeatureTile> tiles;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AmansiSpacing.m),
    decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(16)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: AmansiSpacing.m),
        GridView.count(
          crossAxisCount: _columns,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AmansiSpacing.m,
          childAspectRatio: 0.85,
          children: tiles,
        ),
      ],
    ),
  );
}
