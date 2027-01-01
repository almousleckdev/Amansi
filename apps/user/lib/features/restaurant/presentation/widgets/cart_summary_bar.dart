import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/data/cart_dto.dart';
import '../../../cart/presentation/screens/cart_screen.dart';

class CartSummaryBar extends StatelessWidget {
  const CartSummaryBar({super.key, required this.cart, this.otherRestaurantName});

  final CartDto cart;
  final String? otherRestaurantName;

  void _openCart(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CartScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final other = otherRestaurantName;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AmansiColors.surface,
        border: Border(top: BorderSide(color: AmansiColors.shimmerBase)),
      ),
      child: SafeArea(
        top: false,
        child: AmansiTappable(
          onTap: () => _openCart(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s + 2),
            child: Row(
              children: [
                Badge(
                  backgroundColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  largeSize: 18,
                  offset: const Offset(4, -4),
                  label: AmansiCountBadge(count: cart.itemCount),
                  child: const AmansiIcon(AmansiIcons.cart, color: AmansiColors.primary, size: 32),
                ),
                const SizedBox(width: AmansiSpacing.m),
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          cart.afterSavings.format(localeName),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AmansiColors.textPrimary,
                          ),
                        ),
                      ),
                      if (other != null)
                        Text(
                          l10n.viewCartOfRestaurant(other),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                        )
                      else if (cart.hasSavings)
                        Text(
                          l10n.cartSavings(cart.savings!.format(localeName)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AmansiColors.messageSuccess,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AmansiSpacing.s),
                Expanded(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: AmansiButton(
                      label: l10n.viewCartAction,
                      pill: true,
                      backgroundColor: AmansiColors.accent,
                      foregroundColor: AmansiColors.textPrimary,
                      onPressed: () => _openCart(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
