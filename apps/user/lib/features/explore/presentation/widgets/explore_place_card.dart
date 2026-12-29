import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../home/data/storefront_location_dto.dart';
import '../../../restaurant/presentation/screens/restaurant_screen.dart';
import 'explore_badge.dart';
import 'explore_photo.dart';
import 'explore_place_facts.dart';

class ExplorePlaceCard extends StatelessWidget {
  const ExplorePlaceCard({
    super.key,
    required this.place,
    required this.photoHeight,
    this.nameLines = 2,
    this.badge,
    this.closedLabel,
    this.offer,
  });

  final StorefrontLocationDto place;
  final double photoHeight;
  final int nameLines;
  final ExploreBadge? badge;
  final String? closedLabel;
  final String? offer;

  @override
  Widget build(BuildContext context) {
    final closed = closedLabel;
    final deal = offer;
    return Opacity(
      opacity: place.canOrder ? 1 : 0.6,
      child: Container(
        decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: AmansiTappable(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => RestaurantScreen(locationId: place.id))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  ExplorePhoto(place: place, height: photoHeight),
                  if (badge != null) Positioned(top: AmansiSpacing.s, left: AmansiSpacing.s, child: badge!),
                  if (closed != null)
                    Positioned(
                      bottom: AmansiSpacing.s,
                      left: AmansiSpacing.s,
                      child: ExploreBadge(label: closed, color: AmansiColors.textPrimary),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AmansiSpacing.s + 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.businessDisplayName,
                      maxLines: nameLines,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.25),
                    ),
                    const SizedBox(height: AmansiSpacing.xs),
                    ExplorePlaceFacts(place: place),
                    if (deal != null) ...[
                      const SizedBox(height: AmansiSpacing.xs + 2),
                      ExploreBadge(
                        label: deal,
                        color: AmansiColors.danger.withValues(alpha: 0.1),
                        textColor: AmansiColors.danger,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
