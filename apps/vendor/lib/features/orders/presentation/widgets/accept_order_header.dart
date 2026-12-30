import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';
import 'order_status_circle.dart';

class AcceptOrderHeader extends StatelessWidget {
  const AcceptOrderHeader({super.key, required this.order});

  static const _circleSize = 96.0;

  final VendorOrder order;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.xs, AmansiSpacing.s),
    child: Row(
      children: [
        TickingBuilder(
          builder: (_, now) => OrderStatusCircle(order: order, now: now, size: _circleSize, onDark: true),
        ),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: Text(
            AppLocalizations.of(context).newOrderTitle,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AmansiColors.surface),
          ),
        ),
        AmansiIconButton(
          icon: AmansiIcons.close,
          color: AmansiColors.surface,
          tooltip: AppLocalizations.of(context).closeAction,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}
