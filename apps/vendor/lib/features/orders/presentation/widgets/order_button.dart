import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class OrderButton extends StatelessWidget {
  const OrderButton({super.key, required this.label, required this.onPressed, this.loading = false})
    : secondary = false;

  const OrderButton.secondary({super.key, required this.label, required this.onPressed})
    : secondary = true,
      loading = false;

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool secondary;

  @override
  Widget build(BuildContext context) => AmansiButton(
    label: label,
    loading: loading,
    secondary: secondary,
    pill: true,
    backgroundColor: secondary ? null : AmansiColors.accent,
    foregroundColor: AmansiColors.textPrimary,
    onPressed: onPressed,
  );
}
