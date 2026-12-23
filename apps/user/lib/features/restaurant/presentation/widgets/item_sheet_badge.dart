import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ItemSheetBadge extends StatelessWidget {
  const ItemSheetBadge({super.key, required this.label, this.icon, this.imageUrl});

  final String label;
  final AmansiIconData? icon;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final image = imageUrl;
    final leadingIcon = icon;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + 2, vertical: AmansiSpacing.xs),
      decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (image != null) ...[
            ClipOval(
              child: Image.network(
                image,
                width: 16,
                height: 16,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(width: 16, height: 16),
              ),
            ),
            const SizedBox(width: AmansiSpacing.xs),
          ] else if (leadingIcon != null) ...[
            AmansiIcon(leadingIcon, size: 14, color: AmansiColors.accentDeep),
            const SizedBox(width: AmansiSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
