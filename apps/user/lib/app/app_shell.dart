import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/time/periodic_refresh.dart';
import '../features/explore/presentation/screens/explore_screen.dart';
import '../features/home/presentation/providers/nearby_storefront_list_provider.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/orders/presentation/screens/orders_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../l10n/generated/app_localizations.dart';
import 'floating_cart.dart';
import 'shell_providers.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with PeriodicRefresh<AppShell> {
  static const _screens = [
    HomeScreen(),
    ExploreScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  static const _tabsWithCart = {ShellTab.home, ShellTab.explore};
  static const _tabsWithRestaurants = {ShellTab.home, ShellTab.explore};

  @override
  void refreshFromServer() => ref.invalidate(nearbyStorefrontListProvider);

  @override
  Widget build(BuildContext context) {
    ref.listen(shellTabProvider, (_, tab) {
      if (_tabsWithRestaurants.contains(tab)) refreshFromServer();
    });
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(shellTabProvider);
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: tab.index, children: _screens),
          if (_tabsWithCart.contains(tab))
            const Positioned(right: AmansiSpacing.m, bottom: AmansiSpacing.m, child: FloatingCart()),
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
    );
  }
}
