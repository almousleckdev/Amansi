import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../home/data/storefront_location_dto.dart';

class ExplorePlaceFacts extends StatelessWidget {
  const ExplorePlaceFacts({super.key, required this.place});

  final StorefrontLocationDto place;

  @override
  Widget build(BuildContext context) {
    final rating = place.rating;
    final distance = place.distanceMeters;
    const muted = TextStyle(fontSize: 12, color: AmansiColors.textMuted);
    return Row(
      children: [
        if (rating != null && rating.count > 0) ...[
          const AmansiIcon(AmansiIcons.star, size: 14, color: AmansiColors.accentDeep),
          const SizedBox(width: 2),
          Text(
            rating.average.toStringAsFixed(1),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
          ),
          const SizedBox(width: AmansiSpacing.xs),
          Text('(${rating.count})', style: muted),
          const SizedBox(width: AmansiSpacing.s),
        ],
        if (distance != null)
          Flexible(
            child: Text(
              '${(distance / 1000).toStringAsFixed(1)} km',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
          ),
      ],
    );
  }
}
