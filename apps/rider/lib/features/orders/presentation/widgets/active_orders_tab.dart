import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/presentation/providers/current_delivery_controller.dart';
import '../../../dispatch/presentation/screens/active_delivery_screen.dart';
import 'order_card.dart';
import 'order_tag_tone.dart';
import 'orders_empty_state.dart';
import 'swipeable_order_card.dart';

class ActiveOrdersTab extends ConsumerWidget {
  const ActiveOrdersTab({super.key});

  void _openDetails(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ActiveDeliveryScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(currentDeliveryProvider)
        .when(
          loading: () => const ShimmerListView(itemCount: 2),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(currentDeliveryProvider)),
          data: (delivery) {
            if (delivery == null) {
              return OrdersEmptyState(title: l10n.noActiveDeliveries, message: l10n.noActiveDeliveriesHint);
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.l),
              children: [
                SwipeableOrderCard(
                  actions: [
                    AmansiSwipeAction(
                      label: l10n.ordersSwipeDetails,
                      icon: AmansiIcons.info,
                      color: AmansiColors.primary,
                      onPressed: () => _openDetails(context),
                    ),
                  ],
                  child: OrderCard(
                    reference: delivery.orderReference,
                    statusLabel: l10n.deliveryInProgressStatus,
                    tone: OrderTagTone.success,
                    restaurantName: delivery.pickup.name,
                    leg: delivery.delivery,
                    earning: delivery.driverEarning,
                    time: delivery.assignedAt,
                    onTap: () => _openDetails(context),
                  ),
                ),
              ],
            );
          },
        );
  }
}
