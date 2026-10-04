import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class CartCheckoutBar extends StatelessWidget {
  const CartCheckoutBar({super.key, required this.total, required this.actionLabel, required this.onPressed});

  static const height = 56.0;

  final String total;
  final String actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Container(
      height: height,
      decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(height / 2)),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: AmansiSpacing.l - 2),
              child: Text(
                total,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AmansiColors.surface, fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          AmansiTappable(
            onTap: onPressed,
            child: Container(
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.l),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: enabled ? AmansiColors.surface : AmansiColors.shimmerBase,
                borderRadius: BorderRadius.circular(height / 2),
              ),
              child: Text(
                actionLabel,
                style: TextStyle(
                  color: enabled ? AmansiColors.primary : AmansiColors.textMuted,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
