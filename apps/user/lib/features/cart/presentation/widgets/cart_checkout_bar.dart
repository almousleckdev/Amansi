import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class CartCheckoutBar extends StatelessWidget {
  const CartCheckoutBar({super.key, required this.total, required this.actionLabel, required this.onPressed});

  static const height = 56.0;
  static const actionKey = Key('cart_checkout_bar_action');

  final String total;
  final String actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: AmansiColors.primary,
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
              key: actionKey,
              onTap: onPressed,
              child: Container(
                height: height,
                padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.l + AmansiSpacing.xs),
                alignment: Alignment.center,
                color: enabled ? AmansiColors.success : AmansiColors.primarySoft,
                child: Text(
                  actionLabel,
                  style: TextStyle(
                    color: enabled ? AmansiColors.surface : AmansiColors.surface.withValues(alpha: 0.55),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
