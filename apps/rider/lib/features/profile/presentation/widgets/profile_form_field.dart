import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ProfileFormField extends StatelessWidget {
  const ProfileFormField({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? errorText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          const SizedBox(height: AmansiSpacing.xs),
          AmansiInput(
            hintText: label,
            controller: controller,
            style: AmansiInputStyle.plain,
            keyboardType: keyboardType,
            errorText: errorText,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
