import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/ask_in_sheet.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/presentation/order_refusal.dart';
import '../../../orders/presentation/providers/order_board_provider.dart';
import '../../data/cash_collection.dart';
import '../../data/table_visit.dart';
import '../table_error_message.dart';

class CashReceivedCard extends ConsumerWidget {
  const CashReceivedCard({super.key, required this.visit, required this.canCorrect});

  final TableVisit visit;
  final bool canCorrect;

  Future<void> _correct(BuildContext context, WidgetRef ref, CashCollection collection) {
    final l10n = AppLocalizations.of(context);
    final board = ref.read(orderBoardProvider.notifier);
    return askInSheet(
      context,
      title: l10n.correctCashTitle(collection.amount.format(l10n.localeName)),
      message: l10n.correctCashMessage,
      hintText: l10n.reasonTitle,
      maxLength: OrderRefusal.maxReasonLength,
      submitLabel: l10n.correctCashAction,
      dismissLabel: l10n.cancelAction,
      doneMessage: l10n.cashCorrectedMessage,
      describe: tableErrorMessage,
      send: (reason) => board.changeTable((tables) => tables.correct(visit.id, collection.id, reason)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.cashReceivedTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final collection in visit.cash) ...[
            AmansiFactRow(
              label: formatOperatingTime(collection.collectedAt),
              value: collection.amount.format(l10n.localeName),
            ),
            if (collection.isReversed)
              MutedNote(l10n.cashCancelledNote(collection.reversalReason ?? ''))
            else if (canCorrect)
              Align(
                alignment: Alignment.centerRight,
                child: AmansiTextButton(
                  label: l10n.correctCashAction,
                  onPressed: () => unawaited(_correct(context, ref, collection)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
