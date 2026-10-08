import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ResultsMessage extends StatelessWidget {
  const ResultsMessage({super.key, required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.l),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AmansiColors.textMuted),
          ),
          if (label != null) AmansiTextButton(label: label, onPressed: onAction),
        ],
      ),
    );
  }
}
