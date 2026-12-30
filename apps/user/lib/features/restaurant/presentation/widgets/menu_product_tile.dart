import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../data/menu_product_dto.dart';

class MenuProductTile extends StatelessWidget {
  const MenuProductTile({
    super.key,
    required this.product,
    required this.localeName,
    required this.onTap,
    this.action,
    this.inCart = false,
  });

  static const addButtonSize = 28.0;

  final MenuProductDto product;
  final String localeName;
  final VoidCallback? onTap;
  final Widget? action;
  final bool inCart;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null ? 0.5 : 1,
    child: AmansiDishTile(
      name: product.name,
      note: product.description,
      imageUrl: product.firstImageUrl,
      amount: product.price.formatAmount(localeName),
      symbol: product.price.symbol,
      nameColor: inCart ? AmansiColors.messageWarning : AmansiColors.textPrimary,
      onTap: onTap,
      action: action ?? AmansiAddButton(accent: true, onPressed: onTap, diameter: addButtonSize, iconSize: 20),
    ),
  );
}
