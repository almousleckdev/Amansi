import 'package:flutter/widgets.dart';
import '../icons/amansi_icon_data.dart';

class AmansiSwipeAction {
  const AmansiSwipeAction({required this.label, required this.icon, required this.color, required this.onPressed});

  final String label;
  final AmansiIconData icon;
  final Color color;
  final VoidCallback onPressed;
}
