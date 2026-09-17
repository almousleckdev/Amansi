import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'shimmer_effect.dart';

class ShimmerCircle extends StatelessWidget {
  const ShimmerCircle({super.key, required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: const BoxDecoration(
          color: AmansiColors.shimmerBase,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
