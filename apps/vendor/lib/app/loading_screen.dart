import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AmansiColors.surface,
    body: SafeArea(
      child: Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
    ),
  );
}
