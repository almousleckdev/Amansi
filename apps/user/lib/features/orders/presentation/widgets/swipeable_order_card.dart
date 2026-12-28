import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import '../providers/order_history_provider.dart';
import 'order_card.dart';
import 'order_details_dialog.dart';

class SwipeableOrderCard extends ConsumerWidget {
  const SwipeableOrderCard({
    super.key,
    required this.order,
    required this.onOpen,
    this.actions = const [],
    this.footer,
  });

  final OrderDto order;
  final VoidCallback onOpen;
  final List<Widget> actions;
  final Widget? footer;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.orderRemoveTitle,
      content: l10n.orderRemoveMessage,
      confirmText: l10n.orderRemoveAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(orderRepositoryProvider).removeFromHistory(order.id);
      ref.invalidate(orderHistoryProvider);
      if (context.mounted) showAmansiMessage(context, l10n.orderRemovedMessage, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AmansiSwipeActionRow(
      actions: [
        AmansiSwipeAction(
          label: l10n.ordersSwipeDetails,
          icon: AmansiIcons.info,
          color: AmansiColors.primary,
          onPressed: () => showOrderDetailsDialog(context, order),
        ),
        if (order.status.canBeRemovedFromHistory)
          AmansiSwipeAction(
            label: l10n.ordersSwipeDelete,
            icon: AmansiIcons.delete,
            color: AmansiColors.danger,
            onPressed: () => _remove(context, ref),
          ),
      ],
      child: OrderCard(order: order, onOpen: onOpen, actions: actions, footer: footer),
    );
  }
}
