import '../../../user_auth/presentation/guest/require_sign_in.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../application/item_selection.dart';
import '../../data/menu_product_dto.dart';
import '../providers/restaurant_menu_provider.dart';
import 'item_sheet_body.dart';
import 'item_submission.dart';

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

  Future<ItemSubmission> _addToCart(
    BuildContext context,
    WidgetRef ref,
    ItemSelection selection, {
    bool replaceCart = false,
  }) async {
    if (!await requireSignIn(context, ref)) return const ItemSubmission.cancelled();
    if (!context.mounted) return const ItemSubmission.cancelled();
    final cart = ref.read(cartProvider.notifier);
    try {
      if (replaceCart) await cart.clear();
      await cart.addItem(
        locationId: locationId,
        productId: product.id,
        optionIds: selection.selectedOptionIds,
        quantity: selection.quantity,
      );
      return const ItemSubmission.added();
    } on ApiException catch (error) {
      if (!context.mounted) return const ItemSubmission.cancelled();
      return _handleFailure(context, ref, selection, error);
    }
  }

  Future<ItemSubmission> _handleFailure(
    BuildContext context,
    WidgetRef ref,
    ItemSelection selection,
    ApiException error,
  ) async {
    final l10n = AppLocalizations.of(context);
    if (error.code == 'CONFLICT') {
      final confirmed = await showAmansiConfirmationDialog(
        context: context,
        title: l10n.switchRestaurantTitle,
        content: l10n.switchRestaurantMessage,
        confirmText: l10n.switchRestaurantConfirm,
        cancelText: l10n.cancelAction,
        isDestructive: true,
      );
      if (!context.mounted || !confirmed) return const ItemSubmission.cancelled();
      return _addToCart(context, ref, selection, replaceCart: true);
    }
    return ItemSubmission.failed(
      error.code == 'DOMAIN_RULE_VIOLATED' ? l10n.addToCartUnavailableMessage : localizeApiError(context, error),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(restaurantMenuProvider(locationId)).valueOrNull;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: SafeArea(
        top: false,
        child: ItemSheetBody(
          fillsPage: true,
          product: product,
          actionLabel: (l10n, total) => l10n.addToCartAction(total),
          onSubmit: (sheetContext, selection) => _addToCart(sheetContext, ref, selection),
          vendorName: menu?.location.businessDisplayName,
          vendorLogoUrl: menu?.location.businessLogoUrl,
          vendorRating: menu?.location.rating,
          otherProducts: menu?.allProducts.where((other) => other.id != product.id).toList() ?? const [],
          onRelatedProductTap: (related) => showItemSheet(context: context, locationId: locationId, product: related),
        ),
      ),
    );
  }
}
