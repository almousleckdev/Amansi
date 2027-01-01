import 'package:flutter/widgets.dart';

import '../adaptive/amansi_circle_button.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_badged.dart';

class AmansiContactButton extends StatelessWidget {
  const AmansiContactButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.unreadCount = 0,
    this.accent = false,
  });

  static const _diameter = 40.0;
  static const _iconSize = 20.0;

  final AmansiIconData icon;
  final String label;
  final VoidCallback? onPressed;
  final int unreadCount;
  final bool accent;

  @override
  Widget build(BuildContext context) => AmansiBadged(
    count: unreadCount,
    child: AmansiCircleButton(
      icon: icon,
      tooltip: label,
      backgroundColor: accent ? AmansiColors.accent : AmansiColors.surfaceMuted,
      iconColor: AmansiColors.primary,
      iconSize: _iconSize,
      diameter: _diameter,
      onPressed: onPressed,
    ),
  );
}
