import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../orders/presentation/providers/order_board_provider.dart';
import '../table_error_message.dart';

class WaiterCallPanel extends ConsumerStatefulWidget {
  const WaiterCallPanel({super.key, required this.visitId, required this.call});

  final String visitId;
  final TableCall call;

  @override
  ConsumerState<WaiterCallPanel> createState() => _WaiterCallPanelState();
}

class _WaiterCallPanelState extends ConsumerState<WaiterCallPanel> with ApiActionRunner {
  Future<void> _answer() async {
    final l10n = AppLocalizations.of(context);
    unawaited(ref.read(alertPresenterProvider).stopRinging());
    final answered = await run(
      () => ref
          .read(orderBoardProvider.notifier)
          .changeTable((tables) => tables.answerCall(widget.visitId, widget.call.id)),
      describe: tableErrorMessage,
    );
    if (answered && mounted) showAmansiMessage(context, l10n.waiterComingMessage, tone: AmansiMessageTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mayAnswer = ref.watch(vendorAccountProvider).valueOrNull?.can(VendorPermission.orderUpdate) ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.s,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AmansiSpacing.s,
          runSpacing: AmansiSpacing.s,
          children: [
            AmansiTag(label: l10n.callsWaiterLabel),
            Text(
              TableOrderStrings.of(context).callReason(widget.call.reason),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        if (mayAnswer) ActionButton(label: l10n.answerCallAction, loading: busy, onPressed: _answer),
      ],
    );
  }
}
