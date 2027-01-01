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
        for (var start = 0; start < tiles.length; start += _columns) ...[
          if (start > 0) const SizedBox(height: AmansiSpacing.m),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var place = start; place < start + _columns; place++)
                Expanded(child: place < tiles.length ? tiles[place] : const SizedBox.shrink()),
            ],
          ),
        ],
      ],
    ),
  );
}
