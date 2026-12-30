import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class PhotoCounter extends StatelessWidget {
  const PhotoCounter({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + 2, vertical: AmansiSpacing.xs),
    decoration: BoxDecoration(
      color: AmansiColors.textPrimary.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      '$current/$total',
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AmansiColors.surface),
    ),
  );
}
