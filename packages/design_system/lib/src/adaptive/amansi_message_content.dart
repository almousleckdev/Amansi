import 'package:flutter/widgets.dart';

import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiMessageContent extends StatelessWidget {
  const AmansiMessageContent({super.key, required this.message, required this.style, this.icon});

  static const _iconSize = 20.0;

  final String message;
  final TextStyle style;
  final AmansiIconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon == null) return Text(message, style: style);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AmansiIcon(icon, color: AmansiColors.accentDeep, size: _iconSize),
        const SizedBox(width: AmansiSpacing.s),
        Flexible(child: Text(message, style: style)),
      ],
    );
  }
}
