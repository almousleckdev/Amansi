import 'package:flutter/material.dart';

import '../adaptive/amansi_button.dart';
import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiEmptyState extends StatelessWidget {
  const AmansiEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final AmansiIconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final detail = message;
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AmansiIcon(icon, size: 48, color: AmansiColors.textMuted),
          const SizedBox(height: AmansiSpacing.m),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          if (detail != null) ...[
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
          ],
          if (label != null) ...[
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(label: label, onPressed: onAction, compact: true),
          ],
        ],
      ),
    );
  }
}
