import 'package:flutter/widgets.dart';

import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiNote extends StatelessWidget {
  const AmansiNote({
    super.key,
    required this.message,
    this.title,
    this.icon = AmansiIcons.note,
    this.color = AmansiColors.messageWarning,
    this.backgroundColor,
    this.margin = EdgeInsets.zero,
  });

  static const _tint = 0.18;

  final String message;
  final String? title;
  final AmansiIconData icon;
  final Color color;
  final Color? backgroundColor;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: margin,
    padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
    decoration: BoxDecoration(
      color: backgroundColor ?? AmansiColors.accent.withValues(alpha: _tint),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AmansiIcon(icon, size: 18, color: color),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title case final title?)
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
                ),
              Text(
                message,
                style: TextStyle(
                  fontSize: title == null ? 14 : 13,
                  fontWeight: title == null ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
