import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_tappable.dart';

class AmansiFloatingCartButton extends StatelessWidget {
  const AmansiFloatingCartButton({super.key, required this.count, required this.onPressed, this.tooltip});

  static const size = 60.0;
  static const badgeKey = Key('amansi_floating_cart_badge');

  final int count;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tooltip,
      button: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AmansiColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AmansiColors.textPrimary.withValues(alpha: 0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: AmansiTappable(
                    onTap: onPressed,
                    child: const Center(child: AmansiIcon(AmansiIcons.cart, color: AmansiColors.primary, size: 28)),
                  ),
                ),
              ),
            ),
            if (count > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  key: badgeKey,
                  constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AmansiColors.danger, borderRadius: BorderRadius.all(Radius.circular(11))),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(color: AmansiColors.surface, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
