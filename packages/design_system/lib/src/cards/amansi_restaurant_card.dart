import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_tagged_image.dart';
import 'amansi_status_tone.dart';
import 'amansi_status_pill.dart';

class AmansiRestaurantCard extends StatelessWidget {
  const AmansiRestaurantCard({
    super.key,
    required this.name,
    this.imageUrl,
    this.imageTag,
    this.rating,
    this.ratingCount = 0,
    required this.distanceKm,
    this.address,
    required this.statusLabel,
    required this.isOpen,
    this.statusDetail,
    this.tags = const [],
    this.offerTags = const [],
    this.minOrderLabel,
    this.deliveryLabel,
    required this.canOrder,
    this.cannotOrderReasonText,
    this.footer,
    this.onTap,
  });

  static const imageSize = 92.0;

  final String name;
  final String? imageUrl;
  final String? imageTag;
  final double? rating;
  final int ratingCount;
  final double? distanceKm;
  final String? address;
  final String statusLabel;
  final bool isOpen;
  final String? statusDetail;
  final List<String> tags;
  final List<String> offerTags;
  final String? minOrderLabel;
  final String? deliveryLabel;
  final bool canOrder;
  final String? cannotOrderReasonText;
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final detail = statusDetail;
    final street = address;
    final reason = cannotOrderReasonText;
    final extra = footer;
    return Opacity(
      opacity: canOrder ? 1 : 0.6,
      child: Container(
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AmansiColors.textPrimary.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: AmansiTappable(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AmansiSpacing.m - 4),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AmansiTaggedImage(url: imageUrl, size: imageSize, tag: imageTag),
                    const SizedBox(width: AmansiSpacing.m - 4),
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
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
                          if (minOrderLabel != null || deliveryLabel != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              [?minOrderLabel, ?deliveryLabel].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
                            ),
                          ],
                          if (street != null) ...[
                            const SizedBox(height: AmansiSpacing.xs),
                            Text(
                              street,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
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
                          if (offerTags.isNotEmpty) ...[
                            const SizedBox(height: AmansiSpacing.s),
                            Wrap(
                              spacing: AmansiSpacing.xs,
                              runSpacing: AmansiSpacing.xs,
                              children: [for (final tag in offerTags) _OfferTag(label: tag)],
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
                if (extra != null) ...[const SizedBox(height: AmansiSpacing.m - 4), extra],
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
              const AmansiIcon(AmansiIcons.star, color: AmansiColors.accentDeep, size: 14),
              const SizedBox(width: 2),
              Text(
                average.toStringAsFixed(1),
                style: const TextStyle(color: AmansiColors.accentDeep, fontWeight: FontWeight.w700, fontSize: 13),
              ),
              if (ratingCount > 0)
                Text(' ($ratingCount)', style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
            ],
          ),
        if (distance != null)
          Text(
            '${distance.toStringAsFixed(1)} km',
            style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AmansiColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AmansiColors.primary.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: AmansiColors.primary, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _OfferTag extends StatelessWidget {
  const _OfferTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AmansiColors.danger.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AmansiColors.danger.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: AmansiColors.danger, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
