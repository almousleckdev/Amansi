import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../orders/presentation/providers/order_board_provider.dart';
import '../../data/table_service_repository.dart';
import '../../data/table_visit.dart';
import '../table_error_message.dart';

class TableCompany extends ConsumerStatefulWidget {
  const TableCompany({super.key, required this.visit});

  final TableVisit visit;

  @override
  ConsumerState<TableCompany> createState() => _TableCompanyState();
}

class _TableCompanyState extends ConsumerState<TableCompany> with ApiActionRunner {
  TableVisit get _visit => widget.visit;

  Future<bool> _change(Future<void> Function(TableServiceRepository tables) change) =>
      run(() => ref.read(orderBoardProvider.notifier).changeTable(change), describe: tableErrorMessage);

  Future<void> _remove(TablePerson person) async {
    final l10n = AppLocalizations.of(context);
    final sure = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.removePersonTitle(TableOrderStrings.of(context).nameOf(person)),
      content: l10n.removePersonMessage,
      confirmText: l10n.removePersonAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (sure && mounted) await _change((tables) => tables.removePerson(_visit.id, person.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mayChange =
        _visit.isOpen && (ref.watch(vendorAccountProvider).valueOrNull?.can(VendorPermission.orderUpdate) ?? false);
    return TableCompanyCards(
      people: _visit.people,
      waiting: mayChange ? _visit.waiting : const [],
      onAnswer: (person, {required accept}) =>
          _change((tables) => tables.answerJoinRequest(_visit.id, person.requestId, accept: accept)),
      actionFor: (person) => mayChange && _visit.canRemove(person)
          ? AmansiTextButton(
              label: l10n.removePersonAction,
              color: AmansiColors.danger,
              onPressed: busy ? null : () => unawaited(_remove(person)),
            )
          : null,
    );
  }
}
