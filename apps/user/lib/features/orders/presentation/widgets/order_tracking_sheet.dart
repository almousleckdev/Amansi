import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../tips/presentation/widgets/tip_action_tile.dart';
import '../../application/order_tracking.dart';
import '../../data/order_status.dart';
import '../actions/call_action.dart';
import '../actions/cancel_order_action.dart';
import '../actions/contact_rider_action.dart';
import '../actions/edit_delivery_details_action.dart';
import '../actions/expedite_action.dart';
import '../actions/reorder_action.dart';
import '../formatting/order_stage_label.dart';
import '../formatting/tracking_stage_detail.dart';
import 'arrival_card.dart';
import 'delivery_code_card.dart';
import 'delivery_info_card.dart';
import 'order_items_card.dart';
import 'review_action_tile.dart';
import 'rider_card.dart';

class OrderTrackingSheet extends ConsumerWidget {
  const OrderTrackingSheet({super.key, required this.tracking, required this.initialSize});

  static const _minSize = 0.3;

  final OrderTracking tracking;
  final double initialSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final order = tracking.order;
    final driver = tracking.delivery?.driver;
    final restaurantPhone = order.location.phoneNumber;
    final detail = trackingStageDetail(l10n, tracking, localeName);
    final code = tracking.delivery?.deliveryCode;
    return DraggableScrollableSheet(
      initialChildSize: initialSize,
      minChildSize: _minSize,
      maxChildSize: 1,
      snap: true,
      snapSizes: [initialSize],
      builder: (context, controller) => DecoratedBox(
        decoration: const BoxDecoration(
          color: AmansiColors.surfaceMuted,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 16)],
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.xl),
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: AmansiColors.shimmerBase, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              orderStageLabel(l10n, tracking.stage),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (detail != null)
              Padding(
                padding: const EdgeInsets.only(top: AmansiSpacing.xs),
                child: Text(detail, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
              ),
            const SizedBox(height: AmansiSpacing.m),
            ArrivalCard(
              tracking: tracking,
              onEditAddress: tracking.canEditAddress ? () => editDeliveryDetails(context, ref, order) : null,
              onExpedite: tracking.canExpedite ? () => expediteOrder(context, ref, order.id) : null,
              onCallRestaurant: restaurantPhone == null ? null : () => callPhone(context, ref, restaurantPhone),
              onContactRider: driver == null || tracking.stage.isClosed || !tracking.hasBeenPickedUp
                  ? null
                  : () => contactRider(context, ref, orderId: order.id, driver: driver),
              riderUnread: driver == null
                  ? 0
                  : ref.watch(orderChatUnreadProvider((orderId: order.id, counterpart: ChatRole.rider))),
            ),
            if (tracking.showsDeliveryCode && code != null) ...[
              const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
              DeliveryCodeCard(code: code),
            ],
            if (driver != null && tracking.stage.isRiderAssigned) ...[
              const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
              RiderCard(driver: driver),
              if (tracking.delivery != null && !tracking.stage.isClosed)
                RiderPositionStaleHint(deliveryId: tracking.delivery!.id, message: l10n.trackingRiderPositionStale),
            ],
            if (tracking.canCancel) ...[
              const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
              AmansiButton(
                label: l10n.trackingCancelOrder,
                secondary: true,
                foregroundColor: AmansiColors.danger,
                onPressed: () => cancelOrder(context, ref, order.id),
              ),
            ],
            const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
            OrderItemsCard(order: order),
            const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
            DeliveryInfoCard(order: order),
            if (tracking.stage.isClosed) ...[
              const SizedBox(height: AmansiSpacing.m),
              if (order.status == OrderStatus.delivered) ...[
                ReviewActionTile(order: order, hasRider: driver != null),
                const SizedBox(height: AmansiSpacing.s),
                if (driver != null) ...[TipActionTile(orderId: order.id), const SizedBox(height: AmansiSpacing.s)],
              ],
              AmansiButton(label: l10n.orderAgainAction, onPressed: () => reorderOrder(context, ref, order)),
            ],
          ],
        ),
      ),
    );
  }
}
