import 'package:flutter/widgets.dart';

import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiOfferStrip extends StatelessWidget {
  const AmansiOfferStrip({super.key, required this.title, this.detail, this.icon = AmansiIcons.offer});

  final String title;
  final String? detail;
  final AmansiIconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + AmansiSpacing.xs, vertical: AmansiSpacing.s),
    decoration: BoxDecoration(
      color: AmansiColors.accent.withValues(alpha: 0.22),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        AmansiIcon(icon, color: AmansiColors.messageWarning, size: 20),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AmansiColors.messageWarning),
              ),
              if (detail case final detail?)
                Text(detail, style: const TextStyle(fontSize: 12.5, color: AmansiColors.messageWarning)),
            ],
          ),
        ),
      ],
    ),
  );
}
