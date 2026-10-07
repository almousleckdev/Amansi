import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class TrackingStageBubble extends StatelessWidget {
  const TrackingStageBubble({super.key, required this.logoUrl, required this.title, this.subtitle});

  final String? logoUrl;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final detail = subtitle;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + AmansiSpacing.xs, vertical: AmansiSpacing.s),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AmansiAvatar(
            imageUrl: logoUrl,
            size: 34,
            backgroundColor: AmansiColors.surfaceMuted,
            placeholder: AmansiIcons.restaurant,
          ),
          const SizedBox(width: AmansiSpacing.s),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                if (detail != null)
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
