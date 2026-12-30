import '../icons/amansi_icon_data.dart';

class AmansiNavItem {
  const AmansiNavItem({required this.icon, required this.label, this.badgeCount = 0});

  final AmansiIconData icon;
  final String label;
  final int badgeCount;
}
