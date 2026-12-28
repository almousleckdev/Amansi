import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class EarningsHeroSkeleton extends StatelessWidget {
  const EarningsHeroSkeleton({super.key});

  static const _height = 104.0;

  @override
  Widget build(BuildContext context) => const ShimmerBox(width: double.infinity, height: _height, borderRadius: 20);
}
