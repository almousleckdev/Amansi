import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/dispatch/presentation/providers/location_heartbeat.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/orders/presentation/screens/orders_screen.dart';
import '../l10n/generated/app_localizations.dart';
import 'coming_soon_tab.dart';
import 'rider_tab.dart';
import 'rider_tab_provider.dart';

class RiderShell extends ConsumerWidget {
  const RiderShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(locationHeartbeatProvider);
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(riderTabProvider);
    return Scaffold(
      body: IndexedStack(
        index: tab.index,
        children: [
          HomeScreen(onOpenNotifications: () => showAmansiMessage(context, l10n.featureComingSoonMessage)),
          const OrdersScreen(),
          ComingSoonTab(title: l10n.earningsTabLabel),
          ComingSoonTab(title: l10n.profileTabLabel),
        ],
      ),
      bottomNavigationBar: AmansiNavBar(
        currentIndex: tab.index,
        onTap: (index) => ref.read(riderTabProvider.notifier).state = RiderTab.values[index],
        items: [
          AmansiNavItem(icon: AmansiIcons.home, label: l10n.homeTabLabel),
          AmansiNavItem(icon: AmansiIcons.deliveries, label: l10n.ordersTabLabel),
          AmansiNavItem(icon: AmansiIcons.wallet, label: l10n.earningsTabLabel),
          AmansiNavItem(icon: AmansiIcons.profile, label: l10n.profileTabLabel),
        ],
      ),
    );
  }
}
