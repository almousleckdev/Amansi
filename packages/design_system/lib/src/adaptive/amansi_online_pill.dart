import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_tappable.dart';

class AmansiOnlinePill extends StatelessWidget {
  const AmansiOnlinePill({super.key, required this.online, required this.label, this.hint, required this.onPressed});

  static const _height = 34.0;
  static const _dotSize = 8.0;

  final bool online;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = online ? AmansiColors.success : AmansiColors.textMuted;
    return Semantics(
      button: onPressed != null,
      toggled: online,
      label: label,
      hint: hint,
      excludeSemantics: true,
      child: AmansiTappable(
        onTap: onPressed,
        child: Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + AmansiSpacing.xs),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(_height / 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _dotSize,
                height: _dotSize,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
              const SizedBox(width: AmansiSpacing.s),
              Text(
                label,
                style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
