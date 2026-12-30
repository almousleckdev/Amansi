import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import '../formatting/order_timing.dart';

class OrderStatusCircle extends StatelessWidget {
  const OrderStatusCircle({
    super.key,
    required this.order,
    required this.now,
    this.size = AmansiTimerCircle.defaultSize,
    this.onDark = false,
  });

  final VendorOrder order;
  final DateTime now;
  final double size;
  final bool onDark;

  AmansiIconBadge get _icon => switch (order.status) {
    OrderStatus.readyForPickup => AmansiIconBadge(
      icon: AmansiIcons.deliveries,
      size: size,
      color: AmansiColors.success,
    ),
    OrderStatus.delivered => AmansiIconBadge(icon: AmansiIcons.done, size: size, color: AmansiColors.success),
    OrderStatus.rejected ||
    OrderStatus.cancelled => AmansiIconBadge(icon: AmansiIcons.cancelled, size: size, color: AmansiColors.danger),
    _ => AmansiIconBadge(icon: AmansiIcons.waiting, size: size),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timing = OrderTiming.of(order, now);
    if (timing == null) return _icon;
    return AmansiTimerCircle(
      size: size,
      fraction: timing.fraction,
      label: timing.label,
      caption: order.status == OrderStatus.placed ? l10n.timeLeftCaption : l10n.minutesCaption,
      color: timing.isAlert
          ? AmansiColors.danger
          : onDark
          ? AmansiColors.accent
          : AmansiColors.primarySoft,
      trackColor: onDark ? AmansiColors.primarySoft : AmansiColors.shimmerBase,
      textColor: onDark ? AmansiColors.surface : null,
    );
  }
}
