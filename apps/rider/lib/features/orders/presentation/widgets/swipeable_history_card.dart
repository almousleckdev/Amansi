import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/history_entry_dto.dart';
import '../../../dispatch/data/history_outcome.dart';
import '../providers/history_list_controller.dart';
import 'history_entry_details_sheet.dart';
import 'order_card.dart';
import 'order_tag_tone.dart';
import 'swipeable_order_card.dart';

class SwipeableHistoryCard extends ConsumerWidget {
  const SwipeableHistoryCard({super.key, required this.entry});

  final HistoryEntryDto entry;

  bool get _delivered => entry.outcome == HistoryOutcome.delivered;

  void _showDetails(BuildContext context) {
    showAmansiModalSheet<void>(
      context: context,
      backgroundColor: AmansiColors.surface,
      builder: (_) => HistoryEntryDetailsSheet(entry: entry),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.historyRemoveTitle,
      content: l10n.historyRemoveMessage,
      confirmText: l10n.historyRemoveAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(historyListProvider(entry.outcome).notifier).remove(entry.deliveryId);
      if (context.mounted) showAmansiMessage(context, l10n.historyRemovedMessage, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SwipeableOrderCard(
      actions: [
        AmansiSwipeAction(
          label: l10n.ordersSwipeDetails,
          icon: AmansiIcons.info,
          color: AmansiColors.primary,
          onPressed: () => _showDetails(context),
        ),
        AmansiSwipeAction(
          label: l10n.ordersSwipeDelete,
          icon: AmansiIcons.delete,
          color: AmansiColors.danger,
          onPressed: () => _remove(context, ref),
        ),
      ],
      child: OrderCard(
        reference: entry.orderReference,
        statusLabel: _delivered ? l10n.statusDelivered : l10n.statusCancelled,
        tone: _delivered ? OrderTagTone.success : OrderTagTone.danger,
        restaurantName: entry.pickupName,
        leg: entry.delivery,
        earning: entry.driverEarning,
        time: entry.endedAt ?? entry.assignedAt,
        onTap: () => _showDetails(context),
      ),
    );
  }
}
