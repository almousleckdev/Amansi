import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/closed_row.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_visit.dart';
import '../../data/visit_outcome.dart';
import '../open_table_visit.dart';

class ClosedVisitRow extends ConsumerWidget {
  const ClosedVisitRow({super.key, required this.visit});

  final TableVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unpaid = visit.outcome == VisitOutcome.leftUnpaid;
    final amount = unpaid ? visit.unpaidAmount : visit.paid;
    final moment = amansiMomentLabel(context, visit.closedAt ?? visit.openedAt, ref.watch(clockProvider)());
    return ClosedRow(
      title: [TableOrderStrings.of(context).table(visit.tableNumber), ?visit.customer?.name].join(', '),
      subtitle: unpaid ? '${l10n.leftUnpaidLabel}, $moment' : moment,
      amount: amount.format(l10n.localeName),
      amountColor: unpaid ? AmansiColors.danger : AmansiColors.textPrimary,
      onTap: () => openTableVisit(context, visit.id),
    );
  }
}
