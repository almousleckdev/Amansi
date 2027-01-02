import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_visit.dart';
import '../table_action.dart';

class TableCompany extends ConsumerStatefulWidget {
  const TableCompany({super.key, required this.visit});

  final TableVisit visit;

  @override
  ConsumerState<TableCompany> createState() => _TableCompanyState();
}

class _TableCompanyState extends ConsumerState<TableCompany> with TableAction {
  TableVisit get _visit => widget.visit;

  Future<void> _answer(WaitingPerson person, {required bool accept}) =>
      change(_visit.id, (visits) => visits.answerJoinRequest(_visit.id, person.requestId, accept: accept));

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.tableLeaveTitle,
      content: l10n.tableLeaveMessage,
      confirmText: l10n.tableLeaveAction,
      cancelText: l10n.tableStayAction,
    );
    if (!sure || !mounted) return;
    final left = await change(_visit.id, (visits) => visits.leave(_visit.id));
    if (left && mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TableCompanyCards(
      people: _visit.people,
      waiting: _visit.waiting,
      requestNote: l10n.tableJoinRequestNote,
      onAnswer: _answer,
      actionFor: (person) => person.isMe && _visit.canLeave
          ? AmansiTextButton(label: l10n.tableLeaveAction, onPressed: busy ? null : () => unawaited(_leave()))
          : null,
    );
  }
}
