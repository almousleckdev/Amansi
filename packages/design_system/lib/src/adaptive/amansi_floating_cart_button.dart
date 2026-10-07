import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_tappable.dart';

class AmansiFloatingCartButton extends StatelessWidget {
  const AmansiFloatingCartButton({super.key, required this.count, required this.onPressed, this.tooltip});

  static const size = 52.0;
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
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: AmansiTappable(
                    onTap: onPressed,
                    child: const Center(child: AmansiIcon(AmansiIcons.cart, color: AmansiColors.primary, size: 24)),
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
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AmansiColors.danger, borderRadius: BorderRadius.all(Radius.circular(9))),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(color: AmansiColors.surface, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
