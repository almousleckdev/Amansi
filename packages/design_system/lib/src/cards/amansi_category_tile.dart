import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiCategoryTile extends StatelessWidget {
  const AmansiCategoryTile({super.key, required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AmansiColors.surfaceMuted,
              child: Icon(icon, color: AmansiColors.primary),
            ),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
