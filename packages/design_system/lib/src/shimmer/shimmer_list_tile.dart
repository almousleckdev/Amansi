import 'package:flutter/material.dart';
import '../tokens/amansi_spacing.dart';
import 'shimmer_circle.dart';
import 'shimmer_line.dart';

class ShimmerListTile extends StatelessWidget {
  const ShimmerListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s, horizontal: AmansiSpacing.m),
      child: Row(
        children: [
          const ShimmerCircle(diameter: 40),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ShimmerLine(width: double.infinity),
                SizedBox(height: AmansiSpacing.xs),
                ShimmerLine(width: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
