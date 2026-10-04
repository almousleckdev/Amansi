import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiGlassNavItem {
  const AmansiGlassNavItem({required this.icon, required this.label});

  final AmansiIconData icon;
  final String label;
}

class AmansiGlassNavBar extends StatelessWidget {
  const AmansiGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AmansiGlassNavItem> items;

  @override
  Widget build(BuildContext context) {
    final isIOS = isCupertinoPlatform(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AmansiColors.primary.withValues(alpha: 0.82),
            border: const Border(top: BorderSide(color: Colors.white24, width: 0.5)),
          ),
          child: SafeArea(
            top: false,
            child: isIOS ? _cupertinoBar() : _materialBar(),
          ),
        ),
      ),
    );
  }

  Widget _cupertinoBar() {
    return CupertinoTabBar(
      backgroundColor: Colors.transparent,
      activeColor: Colors.white,
      inactiveColor: Colors.white70,
      currentIndex: currentIndex,
      onTap: onTap,
      items: items
          .map((item) => BottomNavigationBarItem(icon: Icon(item.icon.cupertino), label: item.label))
          .toList(),
    );
  }

  Widget _materialBar() {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected) ? Colors.white : Colors.white70,
            fontSize: 12,
          ),
        ),
      ),
      child: NavigationBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.white24,
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        destinations: items
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon.material, color: Colors.white70),
                selectedIcon: Icon(item.icon.material, color: Colors.white),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
