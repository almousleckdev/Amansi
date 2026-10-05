import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../data/order_dto.dart';

Future<void> reorderOrder(BuildContext context, WidgetRef ref, OrderDto order) async {
  final l10n = AppLocalizations.of(context);
  final navigator = Navigator.of(context);
  try {
    final result = await ref.read(orderReorderServiceProvider).reorder(order);
    ref.invalidate(cartProvider);
    if (!context.mounted) return;
    if (result.added == 0) {
      showAmansiMessage(context, l10n.orderReorderUnavailable);
      return;
    }
    if (!result.isComplete) showAmansiMessage(context, l10n.orderReorderPartial);
    await navigator.push(MaterialPageRoute<void>(builder: (_) => const CartScreen()));
  } on ApiException catch (error) {
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error));
  }
}
