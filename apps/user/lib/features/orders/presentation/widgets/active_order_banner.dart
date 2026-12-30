import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../formatting/order_stage_banner_label.dart';
import '../providers/active_order_id_provider.dart';
import '../providers/order_tracking_provider.dart';
import '../screens/order_tracking_screen.dart';

class ActiveOrderBanner extends ConsumerWidget {
  const ActiveOrderBanner({super.key});

  static const _maxWidth = 320.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderId = ref.watch(activeOrderIdProvider).valueOrNull;
    if (orderId == null) return const SizedBox.shrink();
    final tracking = ref.watch(orderTrackingProvider(orderId)).valueOrNull;
    if (tracking == null || tracking.stage.isClosed) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final arrival = tracking.arrival;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: AmansiTappable(
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: orderId))),
        child: Container(
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.s, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.s),
          decoration: BoxDecoration(
            color: AmansiColors.primary,
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AmansiAvatar(
                imageUrl: tracking.order.business.logoUrl,
                size: 38,
                backgroundColor: AmansiColors.surface,
                placeholder: AmansiIcons.restaurant,
              ),
              const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      orderStageBannerLabel(l10n, tracking.stage),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                    Text(
                      arrival == null
                          ? tracking.order.business.displayName
                          : l10n.activeOrderBannerSubtitleArrival(
                              clockLabel(arrival.earliest, localeName),
                              clockLabel(arrival.latest, localeName),
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AmansiSpacing.s),
              const AmansiIcon(AmansiIcons.chevronRight, size: 18, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
