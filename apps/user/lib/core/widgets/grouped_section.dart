import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class GroupedSection extends StatelessWidget {
  const GroupedSection({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1) const Divider(height: 1, indent: AmansiSpacing.m),
          ],
        ],
      ),
    );
  }
}
