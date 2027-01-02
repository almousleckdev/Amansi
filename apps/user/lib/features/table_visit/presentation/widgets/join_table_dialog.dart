import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/table_reception.dart';
import '../../data/join_request.dart';
import '../../data/join_request_status.dart';
import '../../data/table_visit_repository.dart';
import '../providers/table_reception_provider.dart';
import '../reception_notes.dart';
import '../show_table_visit.dart';
import '../table_error_message.dart';
import 'table_dialog.dart';

class JoinTableDialog extends ConsumerStatefulWidget {
  const JoinTableDialog({super.key, required this.code, required this.reception});

  final String code;
  final TableReception reception;

  @override
  ConsumerState<JoinTableDialog> createState() => _JoinTableDialogState();
}

class _JoinTableDialogState extends ConsumerState<JoinTableDialog> with PeriodicRefresh {
  late JoinRequest? _request = widget.reception.seat.request;
  String? _outcome;
  bool _busy = false;

  @override
  Duration get refreshInterval => const Duration(seconds: 3);

  @override
  void refreshFromServer() {
    if (_request case final request? when !_busy) unawaited(_follow(request));
  }

  Future<void> _follow(JoinRequest request) async {
    final visits = ref.read(tableVisitRepositoryProvider);
    try {
      final seat = await visits.seat(widget.code);
      if (!mounted || _request?.id != request.id || seat.request != null) return;
      if (seat.visitId case final visitId?) return showTableVisit(context, visitId);
      final answer = await visits.joinRequest(request.id);
      if (!mounted || _request?.id != request.id) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _request = null;
        _outcome = answer.status == JoinRequestStatus.refused ? l10n.tableJoinRefused : l10n.tableJoinUnanswered;
      });
    } on ApiException {
      return;
    }
  }

  Future<void> _send(Future<JoinRequest?> Function(TableVisitRepository visits) change) async {
    setState(() => _busy = true);
    try {
      final request = await change(ref.read(tableVisitRepositoryProvider));
      if (!mounted) return;
      setState(() {
        _request = request;
        _outcome = null;
      });
    } on ApiException catch (failure) {
      if (!mounted) return;
      setState(() => _outcome = tableErrorMessage(context, failure));
      if (failure.code == 'TABLE_IS_FREE' || failure.code == 'TABLE_ALREADY_JOINED') {
        ref.invalidate(tableReceptionProvider(widget.code));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<JoinRequest?> _withdraw(TableVisitRepository visits, JoinRequest request) async {
    await visits.withdrawJoinRequest(request.id);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final table = widget.reception.table;
    if (_request case final request?) {
      return TableDialog(
        table: table,
        title: l10n.tableJoinSentTitle,
        messages: [l10n.tableJoinSentMessage],
        actionLabel: l10n.tableJoinCancelAction,
        loading: _busy,
        onPressed: () => _send((visits) => _withdraw(visits, request)),
      );
    }
    return TableDialog(
      table: table,
      title: table.location.businessDisplayName,
      messages: [...receptionNotes(l10n, widget.reception), _outcome ?? l10n.tableJoinMessage],
      actionLabel: l10n.tableJoinAction,
      loading: _busy,
      onPressed: () => _send((visits) => visits.askToJoin(widget.code)),
    );
  }
}
