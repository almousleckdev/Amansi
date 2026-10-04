import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import '../icons/amansi_icons.dart';
import 'amansi_forms.dart';

class AmansiSearchBar extends StatelessWidget {
  const AmansiSearchBar({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    this.backgroundColor = AmansiColors.surfaceMuted,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;
  final FocusNode? focusNode;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
      child: AmansiTextField(
        hintText: hintText,
        controller: controller,
        onChanged: onChanged,
        onTap: onTap,
        readOnly: readOnly,
        autofocus: autofocus,
        focusNode: focusNode,
        prefixIcon: AmansiIcon(AmansiIcons.search, color: Colors.grey.shade500, size: 20),
        dense: true,
      ),
    );
  }
}
