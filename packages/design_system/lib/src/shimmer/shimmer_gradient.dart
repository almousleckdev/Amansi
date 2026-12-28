import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';

const _travel = 2.0;

LinearGradient shimmerGradient(double progress) {
  final centre = -_travel + progress * 2 * _travel;
  return LinearGradient(
    colors: const [AmansiColors.shimmerBase, AmansiColors.shimmerHighlight, AmansiColors.shimmerBase],
    stops: const [0.35, 0.5, 0.65],
    begin: Alignment(centre - 1, 0),
    end: Alignment(centre + 1, 0),
  );
}
