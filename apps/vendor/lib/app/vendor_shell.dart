import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import 'vendor_tab.dart';
import 'vendor_tab_page.dart';
import 'vendor_tab_provider.dart';

class VendorShell extends ConsumerWidget {
  const VendorShell({super.key});

  AmansiNavItem _itemOf(VendorTab tab, AppLocalizations l10n) => switch (tab) {
    VendorTab.orders => AmansiNavItem(icon: AmansiIcons.orders, label: l10n.ordersTabLabel),
    VendorTab.menu => AmansiNavItem(icon: AmansiIcons.restaurant, label: l10n.menuTabLabel),
    VendorTab.messages => AmansiNavItem(icon: AmansiIcons.chat, label: l10n.messagesTabLabel),
    VendorTab.restaurant => AmansiNavItem(icon: AmansiIcons.storefront, label: l10n.restaurantTabLabel),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(vendorTabProvider);
    final items = [for (final tab in VendorTab.values) _itemOf(tab, l10n)];
    return Scaffold(
      body: IndexedStack(
        index: tab.index,
        children: [for (final item in items) VendorTabPage(title: item.label)],
      ),
      bottomNavigationBar: AmansiNavBar(
        currentIndex: tab.index,
        onTap: (index) => ref.read(vendorTabProvider.notifier).state = VendorTab.values[index],
        items: items,
      ),
    );
  }
}
