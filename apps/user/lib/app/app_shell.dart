import 'dart:async';

import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/order_progress/current_bookings_provider.dart';
import '../core/order_progress/order_progress_watcher.dart';
import '../core/push/customer_push_reactions.dart';
import '../core/push/push_preference.dart';
import '../core/push/push_registration_provider.dart';
import '../features/addresses/presentation/providers/current_device_location_provider.dart';
import '../features/explore/presentation/screens/explore_screen.dart';
import '../features/home/presentation/providers/nearby_storefront_list_provider.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/notifications/presentation/providers/unread_count_provider.dart';
import '../features/orders/presentation/providers/active_order_id_provider.dart';
import '../features/orders/presentation/providers/order_history_provider.dart';
import '../features/orders/presentation/screens/orders_screen.dart';
import '../features/orders/presentation/widgets/active_order_banner.dart';
import '../features/orders/presentation/widgets/arrival_alert.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/promotions/presentation/widgets/gift_of_the_day.dart';
import '../features/table_visit/presentation/providers/open_table_visits_provider.dart';
import '../features/table_visit/presentation/widgets/open_table_banner.dart';
import '../features/user_auth/presentation/providers/session_provider.dart';
import '../l10n/generated/app_localizations.dart';
import 'floating_cart.dart';
import 'shell_providers.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with PeriodicRefresh<AppShell> {
  static const _screens = [GiftOfTheDay(child: HomeScreen()), ExploreScreen(), OrdersScreen(), ProfileScreen()];

  static const _tabsWithCart = {ShellTab.home, ShellTab.explore};
  static const _tabsWithRestaurants = {ShellTab.home, ShellTab.explore};
  static const _tabsWithActiveOrder = {ShellTab.home, ShellTab.explore, ShellTab.orders};

  @override
  void refreshFromServer() {
    unawaited(ref.read(currentDeviceLocationProvider.notifier).refresh());
    ref.invalidate(nearbyStorefrontListProvider);
    ref.invalidate(activeOrderIdProvider);
    ref.invalidate(openTableVisitsProvider);
    ref.invalidate(currentBookingsProvider);
    ref.invalidate(unreadCountProvider);
    ref.invalidate(orderHistoryProvider);
  }

  Widget _withOrderNews({required bool enabled, required Widget child}) =>
      enabled ? OrderProgressWatcher(child: ArrivalAlert(child: child)) : child;

  @override
  Widget build(BuildContext context) {
    ref.listen(shellTabProvider, (_, tab) {
      if (_tabsWithRestaurants.contains(tab)) {
        refreshFromServer();
      } else if (tab == ShellTab.orders) {
        ref.invalidate(orderHistoryProvider);
      }
    });
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(shellTabProvider);
    final signedIn = ref.watch(isSignedInProvider);
    final pushAllowed = ref.watch(pushPreferenceProvider).valueOrNull ?? false;
    final reactions = CustomerPushReactions(context: context, ref: ref);
    final unread = signedIn ? ref.watch(unreadCountProvider).valueOrNull : 0;
    final unreadChats = signedIn ? ref.watch(chatUnreadProvider).valueOrNull : 0;
    return UnreadOnAppIcon(
      count: unread == null || unreadChats == null ? null : unread + unreadChats,
      presenter: ref.watch(alertPresenterProvider),
      child: PushListener(
        enabled: signedIn && pushAllowed,
        presenter: ref.watch(alertPresenterProvider),
        shouldDisplay: reactions.shouldDisplay,
        registration: ref.watch(pushRegistrationProvider),
        onArrival: reactions.onArrival,
        onTap: reactions.onTap,
        child: ChatConnectionScope(
          enabled: signedIn,
          child: CallPermissionPrompt(
            child: _withOrderNews(
              enabled: signedIn && pushAllowed,
              child: Scaffold(
                body: Stack(
                  children: [
                    IndexedStack(index: tab.index, children: _screens),
                    Positioned(
                      left: AmansiSpacing.m,
                      right: AmansiSpacing.m,
                      bottom: AmansiSpacing.m,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (_tabsWithCart.contains(tab)) const FloatingCart(),
                          if (_tabsWithActiveOrder.contains(tab)) ...[
                            const SizedBox(height: AmansiSpacing.s),
                            const OpenTableBanner(),
                            const SizedBox(height: AmansiSpacing.s),
                            const ActiveOrderBanner(),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: AmansiNavBar(
                  currentIndex: tab.index,
                  onTap: (index) => ref.read(shellTabProvider.notifier).state = ShellTab.values[index],
                  items: [
                    AmansiNavItem(icon: AmansiIcons.home, label: l10n.homeTabLabel),
                    AmansiNavItem(icon: AmansiIcons.explore, label: l10n.exploreTabLabel),
                    AmansiNavItem(icon: AmansiIcons.orders, label: l10n.ordersTabLabel),
                    AmansiNavItem(icon: AmansiIcons.profile, label: l10n.profileTabLabel),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
