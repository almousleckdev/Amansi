import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/delivered_today_provider.dart';
import 'closed_orders_card.dart';

class DeliveredTodaySection extends ConsumerWidget {
  const DeliveredTodaySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final delivered = ref.watch(deliveredTodayProvider).valueOrNull ?? const [];
    if (delivered.isEmpty) return const SizedBox.shrink();
    return ClosedOrdersCard(
      title: l10n.deliveredTodayTitle,
      orders: delivered,
      subtitleOf: (order) => l10n.deliveredAt(clockLabel(order.deliveredAt!, l10n.localeName)),
    );
  }
}
