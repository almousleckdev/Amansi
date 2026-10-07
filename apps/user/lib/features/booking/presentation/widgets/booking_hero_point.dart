import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class BookingHeroPoint extends StatelessWidget {
  const BookingHeroPoint({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: AmansiIcon(AmansiIcons.check, color: AmansiColors.success, size: 16),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Text(label, style: const TextStyle(color: AmansiColors.textPrimary, fontSize: 13, height: 1.3)),
        ),
      ],
    );
  }
}
