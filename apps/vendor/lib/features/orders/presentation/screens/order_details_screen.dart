import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../messages/presentation/open_order_chat.dart';
import '../../../rider_tracking/presentation/order_rider_section.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import '../providers/order_provider.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../widgets/order_actions.dart';
import '../widgets/order_dishes.dart';
import '../widgets/order_facts.dart';
import '../widgets/order_handover.dart';
import '../widgets/order_status_card.dart';

class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({super.key, required this.order});

  static const _answerable = {OrderStatus.placed, OrderStatus.accepted, OrderStatus.preparing};

  final VendorOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(orderProvider(order.id)).valueOrNull ?? order;
    final sections = [
      OrderStatusCard(order: current),
      if (current.status.isOpen)
        AmansiButton(
          label: l10n.messageCustomerAction,
          secondary: true,
          onPressed: () => openOrderChat(context, ref, orderId: current.id, counterpart: ChatRole.customer),
        ),
      if (current.statusReason case final reason?) AmansiReasonCard(title: l10n.reasonTitle, reason: reason),
      if (current.status == OrderStatus.readyForPickup) ...[
        OrderHandover(code: current.shortCode),
        OrderRiderSection(orderId: current.id),
      ],
      AmansiSectionCard(
        title: l10n.dishesTitle,
        child: OrderDishes(order: current, showImages: true),
      ),
      OrderFacts(order: current),
    ];
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.orderTitle(current.shortCode)),
      body: ListView.separated(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        itemCount: sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: AmansiSpacing.m),
        itemBuilder: (_, index) => sections[index],
      ),
      bottomNavigationBar: _answerable.contains(current.status)
          ? BottomActionBar(child: OrderActions(order: current, canCancel: true))
          : null,
    );
  }
}
