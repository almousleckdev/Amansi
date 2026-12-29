import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class NotificationFact extends StatelessWidget {
  const NotificationFact({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
          ),
        ),
      ],
    ),
  );
}
