import 'package:flutter/material.dart';
import '../tokens/amansi_spacing.dart';
import 'shimmer_box.dart';
import 'shimmer_line.dart';

class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          ShimmerBox(width: double.infinity, height: 120, borderRadius: 12),
          SizedBox(height: AmansiSpacing.s),
          ShimmerLine(width: double.infinity),
          SizedBox(height: AmansiSpacing.xs),
          ShimmerLine(width: 160),
        ],
      ),
    );
  }
}
