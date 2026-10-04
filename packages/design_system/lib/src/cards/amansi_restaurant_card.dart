import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_image_tile.dart';
import 'amansi_status_pill.dart';

class AmansiRestaurantCard extends StatelessWidget {
  const AmansiRestaurantCard({
    super.key,
    required this.name,
    this.imageUrl,
    this.rating,
    this.ratingCount = 0,
    required this.distanceKm,
    this.address,
    required this.statusLabel,
    required this.isOpen,
    this.statusDetail,
    this.tags = const [],
    required this.canOrder,
    this.cannotOrderReasonText,
    this.onTap,
  });

  static const imageSize = 96.0;

  final String name;
  final String? imageUrl;
  final double? rating;
  final int ratingCount;
  final double? distanceKm;
  final String? address;
  final String statusLabel;
  final bool isOpen;
  final String? statusDetail;
  final List<String> tags;
  final bool canOrder;
  final String? cannotOrderReasonText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final detail = statusDetail;
    final street = address;
    final reason = cannotOrderReasonText;
    return Opacity(
      opacity: canOrder ? 1 : 0.6,
      child: Container(
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: AmansiColors.textPrimary.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 3)),
          ],
        ),
        child: AmansiTappable(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AmansiImageTile(url: imageUrl, size: imageSize),
                const SizedBox(width: AmansiSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: AmansiSpacing.s),
                          AmansiStatusPill(
                            label: statusLabel,
                            tone: isOpen ? AmansiStatusTone.positive : AmansiStatusTone.negative,
                          ),
                        ],
                      ),
                      const SizedBox(height: AmansiSpacing.xs),
                      _MetaRow(rating: rating, ratingCount: ratingCount, distanceKm: distanceKm),
                      if (street != null) ...[
                        const SizedBox(height: AmansiSpacing.xs),
                        Text(
                          street,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
                        ),
                      ],
                      if (detail != null) ...[
                        const SizedBox(height: 2),
                        Text(detail, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
                      ],
                      if (tags.isNotEmpty) ...[
                        const SizedBox(height: AmansiSpacing.s),
                        Wrap(
                          spacing: AmansiSpacing.xs,
                          runSpacing: AmansiSpacing.xs,
                          children: [for (final tag in tags) _Tag(label: tag)],
                        ),
                      ],
                      if (!canOrder && reason != null) ...[
                        const SizedBox(height: AmansiSpacing.xs),
                        Text(reason, style: const TextStyle(color: AmansiColors.danger, fontSize: 12)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.rating, required this.ratingCount, required this.distanceKm});

  final double? rating;
  final int ratingCount;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final average = rating;
    final distance = distanceKm;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AmansiSpacing.s,
      children: [
        if (average != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AmansiIcon(AmansiIcons.star, color: AmansiColors.primary, size: 15),
              const SizedBox(width: 2),
              Text(
                average.toStringAsFixed(1),
                style: const TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w700, fontSize: 14),
              ),
              if (ratingCount > 0)
                Text(' ($ratingCount)', style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
            ],
          ),
        if (distance != null)
          Text('${distance.toStringAsFixed(1)} km', style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s, vertical: 3),
      decoration: BoxDecoration(
        color: AmansiColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AmansiColors.primary.withValues(alpha: 0.25)),
      ),
      child: Text(label, style: const TextStyle(color: AmansiColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
