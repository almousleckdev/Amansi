import 'dart:async';

import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/order_board.dart';
import '../providers/order_board_provider.dart';

class OrderRinger extends ConsumerStatefulWidget {
  const OrderRinger({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OrderRinger> createState() => _OrderRingerState();
}

class _OrderRingerState extends ConsumerState<OrderRinger> {
  late final RepeatingAlert _alert;
  late final AppLifecycleListener _lifecycle;
  Set<String> _ringingFor = {};
  bool _isSilent = false;

  @override
  void initState() {
    super.initState();
    _alert = RepeatingAlert(presenter: ref.read(alertPresenterProvider), now: ref.read(clockProvider));
    _lifecycle = AppLifecycleListener(onPause: _leaveItToTheServer);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _alert.stop();
    super.dispose();
  }

  void _leaveItToTheServer() {
    _alert.forget();
    _isSilent = false;
  }

  void _follow(OrderBoard board) {
    if (!ref.read(appInForegroundProvider)()) return;
    final now = ref.read(clockProvider)();
    final deadlines = {
      for (final order in board.waiting)
        if (order.respondBy case final respondBy? when respondBy.isAfter(now)) order.id: respondBy,
    };
    if (deadlines.isEmpty) {
      _silence();
      return;
    }
    final orders = deadlines.keys.toSet();
    if (_alert.isRunning && setEquals(orders, _ringingFor)) return;
    _ringingFor = orders;
    _isSilent = false;
    _alert.start(
      until: deadlines.values.reduce((a, b) => a.isAfter(b) ? a : b),
      every: RingStyle.order.raiseAgainAfter,
      alertFor: _alertFor,
    );
  }

  PushTap _alertFor(Duration left) {
    final l10n = AppLocalizations.of(context);
    final latest = _ringingFor.last;
    final table = ref.read(orderBoardProvider).valueOrNull?.ticketOf(latest);
    return PushTap(
      type: table == null ? RingStyle.newOrderType : RingStyle.newTableOrderType,
      orderId: table == null ? latest : null,
      visitId: table?.visitId,
      title: l10n.newOrderAlertTitle,
      body: l10n.newOrderAlertMessage,
      ringFor: left,
    );
  }

  void _silence() {
    if (_isSilent) return;
    _isSilent = true;
    _alert.forget();
    unawaited(ref.read(alertPresenterProvider).stopRinging());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(orderBoardProvider, (_, next) {
      if (next.valueOrNull case final board?) _follow(board);
    });
    return widget.child;
  }
}
