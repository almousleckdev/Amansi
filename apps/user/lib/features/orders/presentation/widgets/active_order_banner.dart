import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/shell_banner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../formatting/order_stage_banner_label.dart';
import '../providers/active_order_id_provider.dart';
import '../providers/order_tracking_provider.dart';
import '../screens/order_tracking_screen.dart';

class ActiveOrderBanner extends ConsumerWidget {
  const ActiveOrderBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderId = ref.watch(activeOrderIdProvider).valueOrNull;
    if (orderId == null) return const SizedBox.shrink();
    final tracking = ref.watch(orderTrackingProvider(orderId)).valueOrNull;
    if (tracking == null || tracking.stage.isClosed) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final arrival = tracking.arrival;
    return ShellBanner(
      logoUrl: tracking.order.business.logoUrl,
      title: orderStageBannerLabel(l10n, tracking.stage),
      subtitle: arrival == null
          ? tracking.order.business.displayName
          : l10n.activeOrderBannerSubtitleArrival(
              clockLabel(arrival.earliest, localeName),
              clockLabel(arrival.latest, localeName),
            ),
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: orderId))),
    );
  }
}
