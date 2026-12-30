import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import 'dish_availability_switch.dart';

class DishRow extends StatelessWidget {
  const DishRow({super.key, required this.dish, required this.onTap});

  static const _photoSize = 72.0;
  static const _soldOutOpacity = 0.45;

  final Dish dish;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = dish.available;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s, vertical: AmansiSpacing.s + AmansiSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: AmansiTappable(
              onTap: onTap,
              child: Row(
                children: [
                  Opacity(
                    opacity: available ? 1 : _soldOutOpacity,
                    child: AmansiImageTile(
                      url: dish.photos.firstOrNull?.url,
                      size: _photoSize,
                      placeholder: AmansiIcons.restaurant,
                      borderRadius: 12,
                    ),
                  ),
                  const SizedBox(width: AmansiSpacing.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dish.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AmansiColors.textPrimary,
                          ),
                        ),
                        AmansiPrice(amount: dish.price.formatAmount(l10n.localeName), symbol: dish.price.symbol),
                        Text(
                          available ? l10n.dishChoiceCount(dish.choices.length) : l10n.dishSoldOut,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: available ? FontWeight.w400 : FontWeight.w600,
                            color: available ? AmansiColors.textMuted : AmansiColors.messageError,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          DishAvailabilitySwitch(dish: dish),
        ],
      ),
    );
  }
}
