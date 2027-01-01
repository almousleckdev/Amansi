import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';

class TableOrderSteps extends StatelessWidget {
  const TableOrderSteps({super.key, required this.order});

  static const _badge = 32.0;

  final TableOrder order;

  Widget _step(AmansiIconData icon, String label, {required bool reached, DateTime? at}) => Padding(
    padding: const EdgeInsets.only(top: AmansiSpacing.s),
    child: Row(
      children: [
        AmansiIconBadge(
          icon: reached ? AmansiIcons.check : icon,
          size: _badge,
          color: reached ? AmansiColors.success : AmansiColors.textMuted,
        ),
        const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: reached ? AmansiColors.textPrimary : AmansiColors.textMuted,
            ),
          ),
        ),
        if (at != null)
          Text(formatOperatingTime(at), style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _step(AmansiIcons.send, l10n.tableStepSent, reached: true, at: order.receivedAt),
        _step(AmansiIcons.restaurant, l10n.tableStepKitchen, reached: order.acceptedAt != null, at: order.acceptedAt),
        _step(AmansiIcons.table, l10n.tableStepServed, reached: order.servedAt != null, at: order.servedAt),
      ],
    );
  }
}
