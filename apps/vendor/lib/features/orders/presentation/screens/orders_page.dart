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
import '../../../restaurant/presentation/short_restaurant_name.dart';
import '../../../restaurant/presentation/widgets/online_button.dart';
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
  OrdersTab _tab = OrdersTab.waiting;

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
    final notificationsBlocked = ref.watch(pushPermissionProvider).valueOrNull == PushPermissionStatus.denied;
    return Column(
      children: [
        if (!board.upToDate) OrdersWarning(message: l10n.ordersOutdatedMessage),
        if (notificationsBlocked) OrdersWarning(message: l10n.notificationsBlockedMessage),
        PageTabs(
          labels: [l10n.newOrdersTab, l10n.kitchenTab(board.kitchen.length), l10n.readyTab(board.ready.length)],
          badgeCounts: {OrdersTab.waiting.index: board.waiting.length},
          selectedIndex: _tab.index,
          onChanged: (index) => setState(() => _tab = OrdersTab.values[index]),
        ),
        Expanded(
          child: OrderBoardList(
            board: board,
            tab: _tab,
            onRefresh: _refresh,
            onOpenKitchen: () => setState(() => _tab = OrdersTab.kitchen),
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
