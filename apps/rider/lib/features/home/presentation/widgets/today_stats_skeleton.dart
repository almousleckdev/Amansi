import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/glass_panel.dart';

class TodayStatsSkeleton extends StatelessWidget {
  const TodayStatsSkeleton({super.key});

  static const _height = 78.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) const SizedBox(width: AmansiSpacing.s),
          const Expanded(
            child: GlassPanel(
              radius: 14,
              child: ShimmerBox(width: double.infinity, height: _height, borderRadius: 14),
            ),
          ),
        ],
      ],
    );
  }
}
