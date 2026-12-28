import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import '../actions/reorder_action.dart';
import '../providers/reordering_order_id_provider.dart';
import 'order_details_dialog.dart';

class OrderHistoryActions extends ConsumerWidget {
  const OrderHistoryActions({super.key, required this.order});

  static const orderAgainKey = Key('order_history_order_again');
  static const detailsKey = Key('order_history_details');
  static const _diameter = 44.0;
  static const _iconSize = 22.0;

  final OrderDto order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reordering = ref.watch(reorderingOrderIdProvider) == order.id;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AmansiCircleButton(
          key: orderAgainKey,
          icon: AmansiIcons.refresh,
          tooltip: l10n.orderAgainAction,
          backgroundColor: AmansiColors.surfaceMuted,
          iconColor: reordering ? AmansiColors.textMuted : AmansiColors.primary,
          iconSize: _iconSize,
          diameter: _diameter,
          onPressed: reordering ? null : () => reorderOrder(context, ref, order),
        ),
        const SizedBox(width: AmansiSpacing.s),
        AmansiCircleButton(
          key: detailsKey,
          icon: AmansiIcons.info,
          tooltip: l10n.ordersSwipeDetails,
          backgroundColor: AmansiColors.surfaceMuted,
          iconColor: AmansiColors.primary,
          iconSize: _iconSize,
          diameter: _diameter,
          onPressed: () => showOrderDetailsDialog(context, order),
        ),
      ],
    );
  }
}
