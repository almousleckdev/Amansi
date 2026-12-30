import 'dart:async';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../messages/presentation/open_order_chat.dart';
import '../../orders/presentation/providers/order_board_provider.dart';
import '../data/order_rider.dart';
import 'order_rider_provider.dart';
import 'rider_step_label.dart';

class LiveRiderCard extends ConsumerWidget {
  const LiveRiderCard({super.key, required this.orderId, required this.rider});

  static const _mapHeight = 220.0;

  final String orderId;
  final OrderRider rider;

  void _follow(WidgetRef ref, LiveRider? before, LiveRider? after) {
    if (after == null) return;
    if (after.ended != null && before?.ended == null) {
      unawaited(ref.read(orderBoardProvider.notifier).refresh());
    }
    if (after.status != before?.status || after.ended != before?.ended) ref.invalidate(orderRiderProvider(orderId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final liveProvider = liveRiderProvider(rider.deliveryId);
    ref.listen(liveProvider, (before, after) => _follow(ref, before?.valueOrNull, after.valueOrNull));
    final live = ref.watch(liveProvider).valueOrNull;
    if (live?.ended != null) return const SizedBox.shrink();
    final status = live?.status ?? rider.status;
    return AmansiSectionCard(
      title: rider.firstName ?? l10n.riderTitle,
      subtitle: riderStepLabel(l10n, status),
      trailing: AmansiContactButton(
        icon: AmansiIcons.chat,
        label: l10n.messageRiderAction,
        unreadCount: ref.watch(orderChatUnreadProvider((orderId: orderId, counterpart: ChatRole.rider))),
        onPressed: () => openOrderChat(context, ref, orderId: orderId, counterpart: ChatRole.rider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: _mapHeight,
              child: ref.watch(trackingMapBuilderProvider)(
                TrackingMapData(
                  restaurant: rider.restaurant,
                  rider: live?.position ?? rider.position,
                  riderHeadsToCustomer: status.hasBeenPickedUp,
                ),
              ),
            ),
          ),
          RiderPositionStaleHint(deliveryId: rider.deliveryId, message: l10n.riderPositionStale),
        ],
      ),
    );
  }
}
