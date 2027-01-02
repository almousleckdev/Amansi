import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/forms/whole_amount.dart';
import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/chip_choice.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../money/presentation/widgets/headline_amount.dart';
import '../../../orders/presentation/providers/order_board_provider.dart';
import '../../data/table_visit.dart';
import '../cash_suggestions.dart';
import '../table_error_message.dart';

class CollectCashSheet extends ConsumerStatefulWidget {
  const CollectCashSheet({super.key, required this.visit, this.person});

  static Future<bool> show(BuildContext context, TableVisit visit, {TablePerson? person}) async =>
      await showAmansiModalSheet<bool>(
        context: context,
        backgroundColor: AmansiColors.surface,
        builder: (_) => CollectCashSheet(visit: visit, person: person),
      ) ??
      false;

  final TableVisit visit;
  final TablePerson? person;

  MoneyDto get due => person?.dueInCash ?? visit.dueInCash;

  @override
  ConsumerState<CollectCashSheet> createState() => _CollectCashSheetState();
}

class _CollectCashSheetState extends ConsumerState<CollectCashSheet> with ApiActionRunner {
  late final String _requestId = ref.read(requestIdGeneratorProvider).next();
  final TextEditingController _typed = TextEditingController();
  late int? _chosen = _due;

  int get _due => widget.due.amountMinorUnits;

  int get _given => _chosen ?? int.tryParse(_typed.text) ?? 0;

  MoneyDto _money(int amount) => MoneyDto(amountMinorUnits: amount, currency: widget.due.currency);

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _collect() async {
    final l10n = AppLocalizations.of(context);
    final collected = await run(
      () => ref
          .read(orderBoardProvider.notifier)
          .changeTable(
            (tables) => tables.collect(
              widget.visit.id,
              due: widget.due,
              given: _money(_given),
              requestId: _requestId,
              personId: widget.person?.id,
            ),
          ),
      describe: tableErrorMessage,
    );
    if (!collected || !mounted) return;
    showAmansiMessage(context, l10n.cashCollectedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final change = _given - _due;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.m + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeadlineAmount(
              label: widget.person == null
                  ? l10n.cashSheetTitle(widget.visit.tableNumber)
                  : l10n.cashSheetPersonTitle(TableOrderStrings.of(context).nameOf(widget.person!)),
              amount: widget.due,
            ),
            const SizedBox(height: AmansiSpacing.m),
            ChipChoice<int?>(
              label: l10n.customerGivesLabel,
              choices: [...cashSuggestions(_due), null],
              describe: (amount) => amount == null ? l10n.otherAmount : _money(amount).formatAmount(locale),
              isSelected: (amount) => amount == _chosen,
              onSelected: (amount) => setState(() => _chosen = amount),
              backgroundColor: AmansiColors.surfaceMuted,
            ),
            if (_chosen == null) ...[
              const SizedBox(height: AmansiSpacing.m),
              AmansiTextField(
                label: l10n.amountGivenLabel,
                hintText: l10n.amountGivenHint,
                controller: _typed,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: wholeAmountFormatters,
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: AmansiSpacing.m),
            AmansiFactRow(
              label: change < 0 ? l10n.missingAmountLabel : l10n.changeLabel,
              value: _money(change.abs()).format(locale),
            ),
            const SizedBox(height: AmansiSpacing.m),
            ActionButton(label: l10n.cashReceivedAction, loading: busy, onPressed: change < 0 ? null : _collect),
            const SizedBox(height: AmansiSpacing.s),
            ActionButton.secondary(
              label: l10n.notYetAction,
              onPressed: busy ? null : () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
