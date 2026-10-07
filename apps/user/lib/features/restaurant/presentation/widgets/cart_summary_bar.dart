import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/data/cart_dto.dart';
import '../../../cart/presentation/screens/cart_screen.dart';

class CartSummaryBar extends StatelessWidget {
  const CartSummaryBar({super.key, required this.cart, this.otherRestaurantName});

  final CartDto cart;
  final String? otherRestaurantName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    const textStyle = TextStyle(color: AmansiColors.surface, fontWeight: FontWeight.w600);
    final other = otherRestaurantName;
    return SafeArea(
      child: AmansiTappable(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CartScreen())),
        child: Container(
          margin: const EdgeInsets.all(AmansiSpacing.m),
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.m),
          decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s, vertical: AmansiSpacing.xs),
                decoration: BoxDecoration(
                  color: AmansiColors.surface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('${cart.itemCount}', style: textStyle),
              ),
              const SizedBox(width: AmansiSpacing.s),
              Expanded(
                child: Text(
                  other == null ? l10n.viewCartAction.toUpperCase() : l10n.viewCartOfRestaurant(other),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
              ),
              Text(cart.subtotal.format(localeName), style: textStyle.copyWith(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
