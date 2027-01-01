import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../promotions/presentation/promotion_label.dart';
import '../../data/menu_product_dto.dart';

class MenuProductTile extends StatelessWidget {
  const MenuProductTile({
    super.key,
    required this.product,
    required this.localeName,
    required this.onTap,
    this.action,
    this.inCart = false,
    this.restaurantIsNew = false,
    this.hint,
    this.readOnly = false,
  });

  static const addButtonSize = 28.0;

  final MenuProductDto product;
  final String localeName;
  final VoidCallback? onTap;
  final Widget? action;
  final bool inCart;
  final bool restaurantIsNew;
  final String? hint;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final promotion = product.promotion;
    return Opacity(
      opacity: onTap == null && !readOnly ? 0.5 : 1,
      child: AmansiDishTile(
        name: product.name,
        note: hint ?? product.description,
        noteColor: hint == null ? AmansiColors.textMuted : AmansiColors.messageWarning,
        imageUrl: product.firstImageUrl,
        amount: product.currentPrice.formatAmount(localeName),
        formerAmount: product.formerPrice?.formatAmount(localeName),
        tag: promotion == null
            ? (product.isNew && !restaurantIsNew ? l10n.newTag : null)
            : discountLabel(l10n, kind: promotion.kind, value: promotion.value, localeName: localeName),
        symbol: product.price.symbol,
        nameColor: inCart ? AmansiColors.messageWarning : AmansiColors.textPrimary,
        onTap: onTap,
        action: readOnly
            ? const SizedBox.shrink()
            : action ?? AmansiAddButton(accent: true, onPressed: onTap, diameter: addButtonSize, iconSize: 20),
      ),
    );
  }
}
