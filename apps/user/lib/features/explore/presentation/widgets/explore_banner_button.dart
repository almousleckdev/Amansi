import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ExploreBannerButton extends StatelessWidget {
  const ExploreBannerButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: 10),
      decoration: BoxDecoration(color: AmansiColors.accent, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(color: AmansiColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.textPrimary, size: 18),
        ],
      ),
    ),
  );
}
