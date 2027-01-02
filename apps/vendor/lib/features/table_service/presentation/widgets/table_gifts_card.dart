import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../orders/presentation/providers/order_board_provider.dart';
import '../../data/table_gift.dart';
import '../../data/table_visit.dart';
import '../table_error_message.dart';

class TableGiftsCard extends ConsumerStatefulWidget {
  const TableGiftsCard({super.key, required this.visit});

  final TableVisit visit;

  @override
  ConsumerState<TableGiftsCard> createState() => _TableGiftsCardState();
}

class _TableGiftsCardState extends ConsumerState<TableGiftsCard> with ApiActionRunner {
  Future<void> _give(TableGift gift, String name) async {
    final l10n = AppLocalizations.of(context);
    final sure = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.giveGiftQuestion(gift.dishName),
      content: l10n.giveGiftMessage(name),
      confirmText: l10n.giveGiftAction,
      cancelText: l10n.cancelAction,
    );
    if (!sure || !mounted) return;
    final given = await run(
      () => ref.read(orderBoardProvider.notifier).changeTable((tables) => tables.giveGift(widget.visit.id, gift.id)),
      describe: tableErrorMessage,
    );
    if (given && mounted) showAmansiMessage(context, l10n.giftGivenMessage, tone: AmansiMessageTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mayGive = ref.watch(vendorAccountProvider).valueOrNull?.can(VendorPermission.orderUpdate) ?? false;
    return AmansiSectionCard(
      title: l10n.tableGiftsTitle,
      child: Column(
        children: [
          for (final gift in widget.visit.gifts)
            AmansiDetailRow(
              key: ValueKey(gift.id),
              icon: AmansiIcons.gift,
              label: gift.customerName ?? l10n.unknownCustomer,
              value: gift.dishName,
              trailing: mayGive
                  ? AmansiTextButton(
                      label: l10n.giveGiftAction,
                      onPressed: busy ? null : () => unawaited(_give(gift, gift.customerName ?? l10n.unknownCustomer)),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}
