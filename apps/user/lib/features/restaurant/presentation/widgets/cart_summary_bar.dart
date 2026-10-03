import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/data/cart_dto.dart';

class CartSummaryBar extends StatelessWidget {
  const CartSummaryBar({super.key, required this.cart});

  final CartDto cart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return SafeArea(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(AmansiSpacing.m),
        padding: const EdgeInsets.all(AmansiSpacing.m),
        decoration: BoxDecoration(
          color: AmansiColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          l10n.cartBarSummary(cart.itemCount, cart.subtotal.format(localeName)),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
