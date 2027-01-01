import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ActionButton extends StatelessWidget {
  const ActionButton({super.key, required this.label, required this.onPressed, this.loading = false})
    : secondary = false,
      foregroundColor = AmansiColors.textPrimary;

  const ActionButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.foregroundColor = AmansiColors.textPrimary,
  }) : secondary = true,
       loading = false;

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool secondary;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) => AmansiButton(
    label: label,
    loading: loading,
    secondary: secondary,
    pill: true,
    backgroundColor: secondary ? null : AmansiColors.accent,
    foregroundColor: foregroundColor,
    onPressed: onPressed,
  );
}
