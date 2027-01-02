import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/home_shelf.dart';
import '../../../../core/widgets/home_shelf_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../actions/reorder_action.dart';
import '../providers/favourite_orders_provider.dart';
import '../providers/reordering_order_id_provider.dart';

class OrderAgainRow extends ConsumerWidget {
  const OrderAgainRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(favouriteOrdersProvider).valueOrNull ?? const [];
    if (orders.isEmpty) return const SizedBox.shrink();
    final reordering = ref.watch(reorderingOrderIdProvider) != null;
    return HomeShelf(
      title: l10n.orderAgainAction,
      children: [
        for (final order in orders)
          HomeShelfCard(
            key: ValueKey('order-again-${order.id}'),
            imageUrl: order.lines.map((line) => line.imageUrl).nonNulls.firstOrNull ?? order.business.logoUrl,
            title: order.business.displayName,
            detail: order.lines.map((line) => '${line.quantity} ${line.productName}').join(', '),
            note: l10n.orderAgainAction,
            onTap: reordering ? null : () => reorderOrder(context, ref, order),
          ),
      ],
    );
  }
}
