import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../home/data/storefront_location_dto.dart';
import 'explore_badge.dart';
import 'explore_place_card.dart';

class ExploreRanking extends StatelessWidget {
  const ExploreRanking({super.key, required this.places});

  static const _cardWidth = 150.0;
  static const _photoHeight = 100.0;
  static const _podium = 3;

  final List<StorefrontLocationDto> places;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, place) in places.indexed)
          Padding(
            padding: const EdgeInsets.only(right: AmansiSpacing.s + 2),
            child: SizedBox(
              width: _cardWidth,
              child: ExplorePlaceCard(
                place: place,
                photoHeight: _photoHeight,
                nameLines: 1,
                badge: ExploreBadge(
                  label: '${index + 1}',
                  color: index < _podium ? AmansiColors.accent : AmansiColors.surface,
                  textColor: AmansiColors.textPrimary,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
