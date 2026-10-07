import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class BookingTimeNotice extends StatelessWidget {
  const BookingTimeNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m - 4, vertical: AmansiSpacing.s + 2),
      decoration: BoxDecoration(
        color: AmansiColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: AmansiIcon(AmansiIcons.info, color: AmansiColors.danger, size: 16),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Expanded(
            child: Text(message, style: const TextStyle(color: AmansiColors.danger, fontSize: 13, height: 1.3)),
          ),
        ],
      ),
    );
  }
}
