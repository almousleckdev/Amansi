import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../core/widgets/page_tabs.dart';
import '../../../../core/widgets/page_title.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../notifications/presentation/open_notifications.dart';
import '../../../notifications/presentation/providers/unread_count_provider.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../restaurant/presentation/providers/current_location_provider.dart';
import '../../../restaurant/presentation/short_restaurant_name.dart';
import '../../../restaurant/presentation/widgets/online_button.dart';
import '../../../table_service/presentation/widgets/dining_room_view.dart';
import '../providers/order_board.dart';
import '../providers/order_board_provider.dart';
import '../widgets/order_board_list.dart';
import '../widgets/orders_tab.dart';
import '../widgets/orders_warning.dart';
import 'order_history_screen.dart';

class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> with PeriodicRefresh {
  static final _roomIndex = OrdersTab.values.length;

  int _selected = OrdersTab.waiting.index;

  @override
  Duration get refreshInterval => const Duration(seconds: 5);

  @override
  void refreshFromServer() {
    if (!ref.read(appInForegroundProvider)()) return;
    ref.invalidate(pushPermissionProvider);
    unawaited(_refresh());
  }

  Future<void> _refresh() => ref.read(orderBoardProvider.notifier).refresh();

  void _openHistory() =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const OrderHistoryScreen()));

  Widget _board(OrderBoard board) {
    final l10n = AppLocalizations.of(context);
    final locationId = ref.watch(currentLocationProvider)?.id;
    final inRoom = _selected == _roomIndex && locationId != null;
    final tab = OrdersTab.values.elementAtOrNull(_selected) ?? OrdersTab.waiting;
    final notificationsBlocked = ref.watch(pushPermissionProvider).valueOrNull == PushPermissionStatus.denied;
    return Column(
      children: [
        if (!board.upToDate) OrdersWarning(message: l10n.ordersOutdatedMessage),
        if (notificationsBlocked) OrdersWarning(message: l10n.notificationsBlockedMessage),
        PageTabs(
          labels: [
            l10n.newOrdersTab,
            l10n.kitchenTab(board.kitchen.length),
            l10n.readyTab(board.ready.length),
            if (locationId != null) l10n.roomTitle,
          ],
          badgeCounts: {OrdersTab.waiting.index: board.waiting.length},
          selectedIndex: inRoom ? _roomIndex : tab.index,
          onChanged: (index) => setState(() => _selected = index),
        ),
        Expanded(
          child: inRoom
              ? DiningRoomView(locationId: locationId)
              : OrderBoardList(
                  board: board,
                  tab: tab,
                  onRefresh: _refresh,
                  onOpenKitchen: () => setState(() => _selected = OrdersTab.kitchen.index),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final businessName = ref.watch(vendorAccountProvider.select((account) => account.valueOrNull?.businessName));
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        centerTitle: false,
        titleWidget: PageTitle(
          businessName == null ? l10n.ordersTabLabel : shortRestaurantName(businessName),
          semanticsLabel: businessName,
        ),
        actions: [
          const OnlineButton(),
          AmansiNotificationBell(
            unreadCount: ref.watch(unreadCountProvider).valueOrNull ?? 0,
            tooltip: l10n.notificationsTitle,
            onPressed: () => openNotifications(context),
          ),
          AmansiIconButton(icon: AmansiIcons.history, tooltip: l10n.historyTitle, onPressed: _openHistory),
        ],
      ),
      body: ref
          .watch(orderBoardProvider)
          .when(
            loading: () => const ShimmerListView(),
            error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(orderBoardProvider)),
            data: _board,
          ),
    );
  }
}
