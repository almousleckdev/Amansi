import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../home/data/storefront_location_dto.dart';

class ExplorePhoto extends StatelessWidget {
  const ExplorePhoto({super.key, required this.place, required this.height});

  final StorefrontLocationDto place;
  final double height;

  @override
  Widget build(BuildContext context) {
    final url = place.businessCoverImageUrl ?? place.businessLogoUrl;
    final empty = Container(
      height: height,
      width: double.infinity,
      alignment: Alignment.center,
      color: AmansiColors.shimmerBase,
      child: const AmansiIcon(AmansiIcons.storefront, color: AmansiColors.textMuted, size: 32),
    );
    if (url == null) return empty;
    return Image.network(
      url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      cacheHeight: (height * MediaQuery.devicePixelRatioOf(context) * 1.5).round(),
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => empty,
    );
  }
}
