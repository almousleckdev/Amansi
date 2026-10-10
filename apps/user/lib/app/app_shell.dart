import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../features/explore/presentation/screens/explore_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/orders/presentation/screens/orders_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../l10n/generated/app_localizations.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    ExploreScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: AmansiGlassNavBar(
        currentIndex: _index,
        onTap: (index) => setState(() => _index = index),
        items: [
          AmansiGlassNavItem(icon: Icons.home_outlined, label: l10n.homeTabLabel),
          AmansiGlassNavItem(icon: Icons.explore_outlined, label: l10n.exploreTabLabel),
          AmansiGlassNavItem(icon: Icons.receipt_long_outlined, label: l10n.ordersTabLabel),
          AmansiGlassNavItem(icon: Icons.person_outline, label: l10n.profileTabLabel),
        ],
      ),
    );
  }
}
