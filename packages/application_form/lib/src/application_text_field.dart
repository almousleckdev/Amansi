import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'application_field_box.dart';

class ApplicationTextField extends StatelessWidget {
  const ApplicationTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.error,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return ApplicationFieldBox(
      child: AmansiInput(
        controller: controller,
        hintText: hint,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        errorText: error,
        style: AmansiInputStyle.plain,
        textInputAction: TextInputAction.next,
      ),
    );
  }
}
