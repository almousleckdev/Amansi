import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class PromotedBlock extends StatelessWidget {
  const PromotedBlock({super.key, required this.title, required this.subtitle, required this.rows, this.onTap});

  final String title;
  final String subtitle;
  final List<Widget> rows;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AmansiSpacing.s + 2),
    decoration: BoxDecoration(
      color: AmansiColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AmansiColors.shimmerBase),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.s + 2,
      children: [
        AmansiTappable(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
              ),
            ],
          ),
        ),
        ...rows,
      ],
    ),
  );
}
