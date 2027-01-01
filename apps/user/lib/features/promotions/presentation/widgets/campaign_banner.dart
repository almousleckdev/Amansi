import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/campaign_dto.dart';

class CampaignBanner extends StatelessWidget {
  const CampaignBanner({super.key, required this.campaign, required this.onTap});

  final CampaignDto campaign;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s + 2),
      decoration: BoxDecoration(color: AmansiColors.accent, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          const AmansiIcon(AmansiIcons.celebration, color: AmansiColors.primary, size: 28),
          const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  campaign.headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AmansiColors.primary),
                ),
                Text(
                  AppLocalizations.of(context).campaignRestaurantsCelebrate(campaign.restaurantCount),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: AmansiColors.primary),
                ),
              ],
            ),
          ),
          const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.primary, size: 22),
        ],
      ),
    ),
  );
}
