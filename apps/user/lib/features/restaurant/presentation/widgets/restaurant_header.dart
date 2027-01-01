import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/storefront_location_dto.dart';
import '../../../home/data/storefront_status.dart';

class RestaurantHeader extends StatelessWidget {
  const RestaurantHeader({super.key, required this.location});

  final StorefrontLocationDto location;

  bool get _isOpen => location.availability == 'OPEN';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusText = describeAvailability(
      l10n,
      availability: location.availability,
      nextOpensAt: location.nextOpensAt,
    );
    final cannotOrderText = describeCannotOrderReason(l10n, location.cannotOrderReason);
    final pillLabel = _isOpen ? l10n.openStatusLabel : l10n.closedStatusLabel;
    final showBanner = !location.canOrder && cannotOrderText != null && cannotOrderText != statusText;
    final distanceMeters = location.distanceMeters;
    final rating = location.rating;

    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AmansiColors.textPrimary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AmansiImageTile(url: location.businessLogoUrl, size: 56),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.businessDisplayName,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AmansiSpacing.xs),
                    Text(location.address, style: const TextStyle(color: AmansiColors.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: AmansiSpacing.s),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: AmansiSpacing.xs,
                children: [
                  if (location.newSince != null) AmansiTag(label: l10n.newTag),
                  AmansiStatusPill(
                    label: pillLabel,
                    tone: _isOpen ? AmansiStatusTone.positive : AmansiStatusTone.negative,
                  ),
                ],
              ),
            ],
          ),
          if (statusText != pillLabel && !_isOpen) ...[
            const SizedBox(height: AmansiSpacing.s),
            Text(statusText, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
          ],
          if (rating != null || distanceMeters != null) ...[
            const AmansiDivider(spacing: AmansiSpacing.l),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (rating != null) _RatingStat(rating: rating, caption: l10n.ratingStatCaption),
                if (distanceMeters != null)
                  _Stat(value: '${(distanceMeters / 1000).toStringAsFixed(1)} km', caption: l10n.infoDistanceLabel),
              ],
            ),
          ],
          if (showBanner) ...[const SizedBox(height: AmansiSpacing.m), _StatusBanner(message: cannotOrderText)],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.caption, this.leading});

  final String value;
  final String caption;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?leading,
            if (leading != null) const SizedBox(width: AmansiSpacing.xs),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
        Text(
          caption.toUpperCase(),
          style: const TextStyle(color: AmansiColors.textMuted, fontSize: 11, letterSpacing: 0.5),
        ),
      ],
    );
  }
}

class _RatingStat extends StatelessWidget {
  const _RatingStat({required this.rating, required this.caption});

  final RatingSummaryDto rating;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return _Stat(
      value: rating.average.toStringAsFixed(1),
      caption: caption,
      leading: const AmansiStarRating(value: 1, starCount: 1, size: 18),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.s),
      decoration: BoxDecoration(
        color: AmansiColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: const TextStyle(color: AmansiColors.danger)),
    );
  }
}
