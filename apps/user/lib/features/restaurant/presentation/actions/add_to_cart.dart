import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../widgets/item_submission.dart';

Future<ItemSubmission> addToCart(
  BuildContext context,
  WidgetRef ref, {
  required String locationId,
  required String productId,
  List<String> optionIds = const [],
  int quantity = 1,
  bool replaceCart = false,
}) async {
  if (!await requireSignIn(context, ref)) return const ItemSubmission.cancelled();
  if (!context.mounted) return const ItemSubmission.cancelled();
  final cart = ref.read(cartProvider.notifier);
  try {
    if (replaceCart) await cart.clear();
    await cart.addItem(locationId: locationId, productId: productId, optionIds: optionIds, quantity: quantity);
    return const ItemSubmission.added();
  } on ApiException catch (error) {
    if (!context.mounted) return const ItemSubmission.cancelled();
    if (error.code != 'CONFLICT') return ItemSubmission.failed(_describe(context, error));
    if (!await _confirmSwitch(context)) return const ItemSubmission.cancelled();
    if (!context.mounted) return const ItemSubmission.cancelled();
    return addToCart(
      context,
      ref,
      locationId: locationId,
      productId: productId,
      optionIds: optionIds,
      quantity: quantity,
      replaceCart: true,
    );
  }
}

Future<bool> _confirmSwitch(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAmansiConfirmationDialog(
    context: context,
    title: l10n.switchRestaurantTitle,
    content: l10n.switchRestaurantMessage,
    confirmText: l10n.switchRestaurantConfirm,
    cancelText: l10n.cancelAction,
    isDestructive: true,
  );
}

String _describe(BuildContext context, ApiException error) => error.code == 'DOMAIN_RULE_VIOLATED'
    ? AppLocalizations.of(context).addToCartUnavailableMessage
    : localizeApiError(context, error);
