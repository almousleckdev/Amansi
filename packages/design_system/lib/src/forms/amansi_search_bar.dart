import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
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
    this.outlined = false,
    this.actionLabel,
    this.onAction,
  });

  static const actionKey = Key('amansi_search_bar_action');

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
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(28),
        border: outlined ? Border.all(color: AmansiColors.primary, width: 1.5) : null,
      ),
      padding: EdgeInsets.only(left: AmansiSpacing.m, right: label == null ? AmansiSpacing.m : AmansiSpacing.xs),
      child: Row(
        children: [
          Expanded(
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
          ),
          if (label != null)
            AmansiTappable(
              key: actionKey,
              onTap: onAction,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s + AmansiSpacing.xs),
                decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(22)),
                child: Text(
                  label,
                  style: const TextStyle(color: AmansiColors.surface, fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
