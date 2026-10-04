import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.label,
    this.labelColor,
    this.subtitle,
    this.value,
    this.trailing,
    this.showChevron = true,
    this.onTap,
  });

  final String label;
  final Color? labelColor;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AmansiSpacing.m,
          vertical: AmansiSpacing.m,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: labelColor)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
            if (value != null) ...[
              const SizedBox(width: AmansiSpacing.s),
              Flexible(
                child: Text(
                  value!,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: AmansiColors.textMuted),
                ),
              ),
            ],
            if (showChevron) ...[
              const SizedBox(width: 4),
              const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.textMuted),
            ],
          ],
        ),
      ),
    );
  }
}
