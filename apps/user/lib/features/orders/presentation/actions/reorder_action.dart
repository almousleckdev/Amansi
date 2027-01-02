import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../restaurant/application/past_dish.dart';
import '../../application/reorder_result.dart';
import '../../data/order_dto.dart';
import '../providers/reordering_order_id_provider.dart';

Future<void> reorderOrder(BuildContext context, WidgetRef ref, OrderDto order) =>
    orderAgain(context, id: order.id, locationId: order.location.id, dishes: PastDish.ofOrder(order.lines));

Future<void> orderAgain(
  BuildContext context, {
  required String id,
  required String locationId,
  required List<PastDish> dishes,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  if (container.read(reorderingOrderIdProvider) != null) return;
  final l10n = AppLocalizations.of(context);
  final navigator = Navigator.of(context);
  final ReorderResult result;
  container.read(reorderingOrderIdProvider.notifier).state = id;
  try {
    final basket = await container.read(cartProvider.future);
    if (basket.lines.isNotEmpty) {
      if (!context.mounted) return;
      final replace = await showAmansiConfirmationDialog(
        context: context,
        title: l10n.replaceBasketTitle,
        content: l10n.replaceBasketMessage,
        confirmText: l10n.replaceBasketAction,
        cancelText: l10n.cancelAction,
      );
      if (!replace) return;
    }
    result = await container.read(orderReorderServiceProvider).reorder(locationId, dishes);
  } on ApiException catch (error) {
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    return;
  } finally {
    container.read(reorderingOrderIdProvider.notifier).state = null;
    container.invalidate(cartProvider);
  }
  if (!context.mounted) return;
  if (result.added == 0) {
    showAmansiMessage(context, l10n.orderReorderUnavailable, tone: AmansiMessageTone.warning);
    return;
  }
  if (!result.isComplete) showAmansiMessage(context, l10n.orderReorderPartial, tone: AmansiMessageTone.warning);
  await navigator.push(MaterialPageRoute<void>(builder: (_) => const CartScreen()));
}
