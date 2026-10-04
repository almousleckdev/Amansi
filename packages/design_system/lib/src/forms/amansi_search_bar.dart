import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_input.dart';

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
    this.outlined = false,
    this.actionLabel,
    this.onAction,
  });

  static const actionKey = Key('amansi_search_bar_action');
  static const height = 44.0;

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;
  final FocusNode? focusNode;
  final Color backgroundColor;
  final bool outlined;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(height / 2),
        border: outlined ? Border.all(color: AmansiColors.primary, width: 1.2) : null,
      ),
      padding: EdgeInsets.only(left: AmansiSpacing.m - 2, right: label == null ? AmansiSpacing.m : 5),
      child: Row(
        children: [
          Expanded(
            child: Align(
              child: AmansiInput(
                hintText: hintText,
                controller: controller,
                onChanged: onChanged,
                onTap: onTap,
                readOnly: readOnly,
                autofocus: autofocus,
                focusNode: focusNode,
                style: AmansiInputStyle.plain,
                prefix: AmansiIcon(AmansiIcons.search, color: Colors.grey.shade500, size: 18),
              ),
            ),
          ),
          if (label != null)
            AmansiTappable(
              key: actionKey,
              onTap: onAction,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m - 2, vertical: 7),
                decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(16)),
                child: Text(
                  label,
                  style: const TextStyle(color: AmansiColors.surface, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
