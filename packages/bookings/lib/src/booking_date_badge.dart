import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class BookingDateBadge extends StatelessWidget {
  const BookingDateBadge({super.key, required this.month, required this.day});

  final String month;
  final String day;

  @override
  Widget build(BuildContext context) => Container(
    width: 56,
    padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
    decoration: BoxDecoration(
      color: AmansiColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Text(
          month,
          style: const TextStyle(
            color: AmansiColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          day,
          style: const TextStyle(color: AmansiColors.primary, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
