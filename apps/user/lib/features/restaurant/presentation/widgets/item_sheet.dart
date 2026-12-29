import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../reviews/presentation/widgets/restaurant_reviews_preview.dart';
import '../../application/product_share_text.dart';
import '../../data/menu_product_dto.dart';
import '../actions/add_to_cart.dart';
import '../actions/open_restaurant_chat.dart';
import '../providers/restaurant_menu_provider.dart';
import 'item_sheet_actions.dart';
import 'item_sheet_body.dart';

Future<void> showItemSheet({
  required BuildContext context,
  required String locationId,
  required MenuProductDto product,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ItemSheet(locationId: locationId, product: product),
    ),
  );
}

class ItemSheet extends ConsumerWidget {
  const ItemSheet({super.key, required this.locationId, required this.product});

  final String locationId;
  final MenuProductDto product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(restaurantMenuProvider(locationId)).valueOrNull;
    final location = menu?.location;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: SafeArea(
        top: false,
        child: ItemSheetBody(
          fillsPage: true,
          product: product,
          actionLabel: (l10n, total) => l10n.addToCartAction(total),
          onSubmit: (sheetContext, selection) => addToCart(
            sheetContext,
            ref,
            locationId: locationId,
            productId: product.id,
            optionIds: selection.selectedOptionIds,
            quantity: selection.quantity,
          ),
          vendorName: location?.businessDisplayName,
          vendorLogoUrl: location?.businessLogoUrl,
          vendorRating: location?.rating,
          actions: location == null
              ? null
              : ItemSheetActions(
                  onChat: () => openRestaurantChat(context, ref, businessId: location.businessId),
                  onShare: () => ref
                      .read(externalActionsProvider)
                      .share(productShareText(product, location, Localizations.localeOf(context).languageCode)),
                ),
          reviews: RestaurantReviewsPreview(locationId: locationId),
          otherProducts: menu?.allProducts.where((other) => other.id != product.id).toList() ?? const [],
          onRelatedProductTap: (related) => showItemSheet(context: context, locationId: locationId, product: related),
        ),
      ),
    );
  }
}
