import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../../restaurant/data/menu_product_dto.dart';
import '../../../restaurant/presentation/widgets/item_sheet_body.dart';
import '../../../restaurant/presentation/widgets/item_submission.dart';
import '../../../restaurant/presentation/widgets/menu_product_tile.dart';
import '../../application/draft_dish.dart';

Future<DraftDish?> pickBookingDish(BuildContext context, RestaurantMenuDto menu, String actionLabel) async {
  final localeName = Localizations.localeOf(context).languageCode;
  final product = await showAmansiModalSheet<MenuProductDto>(
    context: context,
    builder: (sheetContext) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      children: [
        for (final product in menu.allProducts)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs),
            child: MenuProductTile(
              product: product,
              localeName: localeName,
              onTap: () => Navigator.of(sheetContext).pop(product),
            ),
          ),
      ],
    ),
  );
  if (product == null || !context.mounted) return null;
  DraftDish? chosen;
  await showAmansiModalSheet<void>(
    context: context,
    builder: (_) => ItemSheetBody(
      product: product,
      actionLabel: (l10n, total) => '$actionLabel · $total',
      onSubmit: (_, selection) async {
        chosen = DraftDish.fromSelection(selection);
        return const ItemSubmission.added();
      },
    ),
  );
  return chosen;
}
