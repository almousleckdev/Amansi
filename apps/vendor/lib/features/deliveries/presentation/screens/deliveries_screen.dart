import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/presentation/open_order_by_id.dart';
import '../providers/delivery_list_provider.dart';
import '../widgets/delivery_card.dart';

class DeliveriesScreen extends ConsumerStatefulWidget {
  const DeliveriesScreen({super.key});

  @override
  ConsumerState<DeliveriesScreen> createState() => _DeliveriesScreenState();
}

class _DeliveriesScreenState extends ConsumerState<DeliveriesScreen> with ApiActionRunner, PeriodicRefresh {
  @override
  void refreshFromServer() {
    if (!ref.read(appInForegroundProvider)()) return;
    unawaited(ref.read(deliveryListProvider.notifier).refreshUnlessScrolled());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.deliveriesTitle),
      body: PagedListView(
        list: ref.watch(deliveryListProvider),
        onRetry: () => ref.invalidate(deliveryListProvider),
        onRefresh: ref.read(deliveryListProvider.notifier).refreshQuietly,
        onLoadMore: () => unawaited(ref.read(deliveryListProvider.notifier).loadMore()),
        empty: AmansiEmptyState(
          icon: AmansiIcons.bicycle,
          title: l10n.noDeliveriesTitle,
          message: l10n.noDeliveriesMessage,
        ),
        builder: (deliveries) => [
          for (final delivery in deliveries)
            Padding(
              key: ValueKey(delivery.id),
              padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
              child: DeliveryCard(
                delivery: delivery,
                onTap: () => unawaited(run(() => openOrderById(context, ref, delivery.orderId))),
              ),
            ),
        ],
      ),
    );
  }
}
