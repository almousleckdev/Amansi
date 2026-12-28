import 'package:flutter/widgets.dart';

import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiMessageContent extends StatelessWidget {
  const AmansiMessageContent({super.key, required this.message, required this.icon});

  static const _iconSize = 20.0;
  static const _style = TextStyle(
    color: AmansiColors.surface,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.3,
    decoration: TextDecoration.none,
  );

  final String message;
  final AmansiIconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AmansiIcon(icon, color: AmansiColors.surface, size: _iconSize),
          const SizedBox(width: AmansiSpacing.s),
          Flexible(child: Text(message, style: _style)),
        ],
      ),
    );
  }
}
