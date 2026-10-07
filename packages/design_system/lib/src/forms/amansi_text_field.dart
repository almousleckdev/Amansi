import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_input_style.dart';
import 'amansi_input.dart';

class AmansiTextField extends StatelessWidget {
  const AmansiTextField({
    super.key,
    this.label,
    required this.hintText,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.errorText,
    this.inputFormatters,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.textInputAction,
    this.onSubmitted,
    this.dense = false,
    this.autofocus = false,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
  });

  final String? label;
  final String hintText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool dense;
  final bool autofocus;
  final FocusNode? focusNode;
  final bool readOnly;
  final VoidCallback? onTap;
  final int? minLines;
  final int maxLines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.xs),
        ],
        AmansiInput(
          hintText: hintText,
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          autofocus: autofocus,
          focusNode: focusNode,
          readOnly: readOnly,
          onTap: onTap,
          minLines: minLines,
          maxLines: maxLines,
          maxLength: maxLength,
          errorText: errorText,
          prefix: prefixIcon,
          suffix: suffixIcon,
          style: dense ? AmansiInputStyle.plain : AmansiInputStyle.underline,
        ),
      ],
    );
  }
}
