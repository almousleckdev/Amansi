import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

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
            child: ShimmerBox(width: double.infinity, height: _height),
          ),
        ],
      ],
    );
  }
}
