import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'application_field_box.dart';
import 'application_problem_spot.dart';

class ApplicationTextField extends StatelessWidget {
  const ApplicationTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.error,
    this.unit,
    this.maxLines = 1,
    this.color = AmansiColors.surface,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? error;
  final String? unit;
  final int maxLines;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final measure = unit;
    return ApplicationProblemSpot(
      present: error != null,
      child: ApplicationFieldBox(
        color: color,
        child: AmansiInput(
          controller: controller,
          hintText: hint,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          errorText: error,
          minLines: 1,
          maxLines: maxLines,
          suffix: measure == null
              ? null
              : Text(measure, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          style: AmansiInputStyle.plain,
          textInputAction: TextInputAction.next,
        ),
      ),
    );
  }
}
