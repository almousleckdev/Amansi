import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class BookingTimeSlotChip extends StatelessWidget {
  const BookingTimeSlotChip({super.key, required this.label, required this.selected, required this.onTap});

  static const height = 40.0;

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  bool get _available => onTap != null;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AmansiColors.primary : (_available ? AmansiColors.surfaceMuted : AmansiColors.surface),
          borderRadius: BorderRadius.circular(12),
          border: _available ? null : Border.all(color: AmansiColors.shimmerBase),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AmansiColors.surface : (_available ? AmansiColors.textPrimary : AmansiColors.shimmerBase),
            decoration: _available ? null : TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}
