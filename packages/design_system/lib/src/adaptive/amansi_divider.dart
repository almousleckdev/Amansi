import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';

class AmansiDivider extends StatelessWidget {
  const AmansiDivider({super.key, this.indent = 0, this.spacing = 0});

  final double indent;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(indent, spacing / 2, 0, spacing / 2),
      child: const SizedBox(
        height: 1,
        width: double.infinity,
        child: ColoredBox(color: AmansiColors.surfaceMuted),
      ),
    );
  }
}
