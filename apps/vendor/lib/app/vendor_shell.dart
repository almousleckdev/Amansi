import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/push/push_registration_provider.dart';
import '../core/push/vendor_push_reactions.dart';
import '../features/menu/presentation/screens/menu_page.dart';
import '../features/orders/presentation/providers/order_board_provider.dart';
import '../features/orders/presentation/screens/orders_page.dart';
import '../features/orders/presentation/widgets/order_ringer.dart';
import '../features/restaurant/presentation/restaurant_page.dart';
import '../l10n/generated/app_localizations.dart';
import 'vendor_tab.dart';
import 'vendor_tab_page.dart';
import 'vendor_tab_provider.dart';

class VendorShell extends ConsumerWidget {
  const VendorShell({super.key});

  AmansiNavItem _itemOf(VendorTab tab, AppLocalizations l10n, int waitingOrders) => switch (tab) {
    VendorTab.orders => AmansiNavItem(icon: AmansiIcons.orders, label: l10n.ordersTabLabel, badgeCount: waitingOrders),
    VendorTab.menu => AmansiNavItem(icon: AmansiIcons.restaurant, label: l10n.menuTabLabel),
    VendorTab.messages => AmansiNavItem(icon: AmansiIcons.chat, label: l10n.messagesTabLabel),
    VendorTab.restaurant => AmansiNavItem(icon: AmansiIcons.storefront, label: l10n.restaurantTabLabel),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(vendorTabProvider);
    final waitingOrders = ref.watch(orderBoardProvider.select((board) => board.valueOrNull?.waiting.length ?? 0));
    final items = [for (final tab in VendorTab.values) _itemOf(tab, l10n, waitingOrders)];
    final reactions = VendorPushReactions(context: context, ref: ref);
    return PushListener(
      registration: ref.watch(pushRegistrationProvider),
      presenter: ref.watch(alertPresenterProvider),
      shouldDisplay: reactions.shouldDisplay,
      onArrival: reactions.onArrival,
      onTap: reactions.onTap,
      child: OrderRinger(
        child: Scaffold(
          body: IndexedStack(
            index: tab.index,
            children: [
              const OrdersPage(),
              const MenuPage(),
              VendorTabPage(title: l10n.messagesTabLabel),
              const RestaurantPage(),
            ],
          ),
          bottomNavigationBar: AmansiNavBar(
            currentIndex: tab.index,
            onTap: (index) => ref.read(vendorTabProvider.notifier).state = VendorTab.values[index],
            items: items,
          ),
        ),
      ),
    );
  }
}
