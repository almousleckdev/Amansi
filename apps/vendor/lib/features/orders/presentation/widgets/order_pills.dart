import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import '../formatting/order_timing.dart';

class OrderPills extends StatelessWidget {
  const OrderPills({super.key, required this.order, required this.now});

  final VendorOrder order;
  final DateTime now;

  bool get _late => order.status != OrderStatus.placed && (OrderTiming.of(order, now)?.isAlert ?? false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AmansiSpacing.xs,
      runSpacing: AmansiSpacing.xs,
      children: [
        if (_late) AmansiStatusPill(label: l10n.lateLabel, tone: AmansiStatusTone.negative),
        if (order.expediteRequested && order.status.isOpen)
          AmansiStatusPill(label: l10n.hurryLabel, tone: AmansiStatusTone.warning),
      ],
    );
  }
}
