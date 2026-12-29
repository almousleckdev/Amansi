import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/storefront_location_dto.dart';
import '../../../promotions/data/location_offers_dto.dart';
import '../../../promotions/presentation/promotion_label.dart';
import 'explore_place_card.dart';

class ExplorePhotoWall extends StatelessWidget {
  const ExplorePhotoWall({super.key, required this.places, required this.offers});

  static const _tall = 180.0;
  static const _short = 130.0;

  final List<StorefrontLocationDto> places;
  final Map<String, LocationOffersDto> offers;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: _column(context, 0)),
      const SizedBox(width: AmansiSpacing.s + 2),
      Expanded(child: _column(context, 1)),
    ],
  );

  Widget _column(BuildContext context, int side) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return Column(
      children: [
        for (var index = side; index < places.length; index += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.s + 2),
            child: ExplorePlaceCard(
              place: places[index],
              photoHeight: (index ~/ 2 + side).isEven ? _tall : _short,
              closedLabel: places[index].availability == 'OPEN' ? null : l10n.closedStatusLabel,
              offer: offerChips(
                l10n,
                offers[places[index].id] ?? LocationOffersDto.none,
                localeName,
                max: 1,
              ).firstOrNull,
            ),
          ),
      ],
    );
  }
}
