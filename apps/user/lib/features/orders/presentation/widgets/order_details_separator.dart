import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class OrderDetailsSeparator extends StatelessWidget {
  const OrderDetailsSeparator({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: AmansiSpacing.m),
    child: AmansiDivider(),
  );
}
