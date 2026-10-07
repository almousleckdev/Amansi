import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/order_stage.dart';
import '../../application/order_tracking.dart';
import '../actions/cancel_order_action.dart';
import '../formatting/arrival_window_label.dart';
import '../formatting/order_stage_label.dart';
import '../map/tracking_map_data.dart';
import '../providers/tracking_map_builder_provider.dart';
import 'order_tracking_sheet.dart';
import 'tracking_stage_bubble.dart';
import 'tracking_top_bar.dart';

class OrderTrackingBody extends ConsumerWidget {
  const OrderTrackingBody({super.key, required this.tracking, required this.onRefresh});

  static const _openSheetSize = 0.46;
  static const _closedSheetSize = 0.7;

  final OrderTracking tracking;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final height = MediaQuery.sizeOf(context).height;
    final sheetSize = tracking.stage.isClosed ? _closedSheetSize : _openSheetSize;
    final arrival = tracking.arrival;
    final mapData = TrackingMapData(
      customer: tracking.customerPosition,
      restaurant: tracking.restaurantPosition,
      rider: tracking.riderPosition,
      roadRoute: tracking.delivery?.route ?? const [],
      riderHeadsToCustomer: tracking.stage == OrderStage.riderOnTheWay || tracking.stage == OrderStage.riderArrived,
      bottomInset: height * sheetSize,
    );
    return Stack(
      children: [
        Positioned.fill(child: ref.watch(trackingMapBuilderProvider)(mapData)),
        Positioned(
          left: AmansiSpacing.m,
          right: AmansiSpacing.m,
          top: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(top: AmansiSpacing.s),
              child: Column(
                children: [
                  TrackingTopBar(
                    onBack: () => Navigator.of(context).maybePop(),
                    onRefresh: onRefresh,
                    refreshTooltip: l10n.trackingRefreshTooltip,
                    onCancel: tracking.canCancel ? () => cancelOrder(context, ref, tracking.order.id) : null,
                    cancelTooltip: l10n.trackingCancelOrder,
                  ),
                  const SizedBox(height: AmansiSpacing.s),
                  TrackingStageBubble(
                    logoUrl: tracking.order.business.logoUrl,
                    title: orderStageLabel(l10n, tracking.stage),
                    subtitle: arrival == null
                        ? tracking.order.business.displayName
                        : arrivalWindowLabel(arrival, localeName),
                  ),
                ],
              ),
            ),
          ),
        ),
        OrderTrackingSheet(tracking: tracking, initialSize: sheetSize),
      ],
    );
  }
}
