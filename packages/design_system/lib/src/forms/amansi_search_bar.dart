import 'package:flutter/material.dart';
import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_input_style.dart';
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
  static const height = 36.0;
  static const _iconSize = 16.0;
  static const _actionInset = 4.0;
  static const _actionHeight = 28.0;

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
        border: outlined ? Border.all(color: AmansiColors.accent, width: 1.6) : null,
      ),
      padding: EdgeInsets.only(left: AmansiSpacing.m - 2, right: label == null ? AmansiSpacing.m : _actionInset),
      child: Row(
        children: [
          AmansiIcon(AmansiIcons.search, color: Colors.grey.shade500, size: _iconSize),
          const SizedBox(width: AmansiSpacing.s),
          Expanded(
            child: AmansiInput(
              hintText: hintText,
              controller: controller,
              onChanged: onChanged,
              onTap: onTap,
              readOnly: readOnly,
              autofocus: autofocus,
              focusNode: focusNode,
              style: AmansiInputStyle.search,
            ),
          ),
          if (label != null)
            AmansiTappable(
              key: actionKey,
              onTap: onAction,
              child: SizedBox(
                height: height,
                child: Center(
                  child: Container(
                    height: _actionHeight,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m - 4),
                    decoration: BoxDecoration(
                      color: AmansiColors.accent,
                      borderRadius: BorderRadius.circular(_actionHeight / 2),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AmansiColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
