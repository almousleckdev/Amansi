import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';

String orderMoment(AppLocalizations l10n, VendorOrder order, DateTime now) {
  final minutesPaid = now.difference(order.receivedAt).inMinutes;
  final paid = minutesPaid < 1 ? l10n.paidNow : l10n.paidAgo(minutesPaid);
  final expectedReadyAt = order.expectedReadyAt;
  final readyAt = order.readyAt;
  return switch (order.status) {
    OrderStatus.accepted => l10n.notStarted,
    OrderStatus.preparing when expectedReadyAt != null => l10n.expectedAt(clockLabel(expectedReadyAt, l10n.localeName)),
    OrderStatus.readyForPickup when readyAt != null => _ready(l10n, readyAt, now),
    _ => paid,
  };
}

String _ready(AppLocalizations l10n, DateTime readyAt, DateTime now) {
  final waited = now.difference(readyAt);
  if (waited.inMinutes < 1) return l10n.readyNow;
  if (waited.inHours < 1) return l10n.readySince(waited.inMinutes);
  return l10n.readyAt(clockLabel(readyAt, l10n.localeName));
}
