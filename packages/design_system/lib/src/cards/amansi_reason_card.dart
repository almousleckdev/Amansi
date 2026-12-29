import '../icons/amansi_icon.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'package:flutter/material.dart';

class AmansiReasonCard extends StatelessWidget {
  const AmansiReasonCard({super.key, required this.title, required this.reason});

  final String title;
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final text = reason;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AmansiColors.danger.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AmansiIcon(AmansiIcons.cancelled, color: AmansiColors.danger, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AmansiColors.danger),
              ),
            ],
          ),
          if (text != null) ...[const SizedBox(height: 8), Text(text, style: const TextStyle(height: 1.4))],
        ],
      ),
    );
  }
}
