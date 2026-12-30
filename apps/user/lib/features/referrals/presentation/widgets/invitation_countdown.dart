import 'dart:async';

import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/invitation_time_left.dart';

class InvitationCountdown extends ConsumerStatefulWidget {
  const InvitationCountdown({super.key, required this.expiresAt, required this.onExpired, this.color = Colors.white});

  static const labelKey = Key('invitation_countdown');

  final DateTime expiresAt;
  final VoidCallback onExpired;
  final Color color;

  @override
  ConsumerState<InvitationCountdown> createState() => _InvitationCountdownState();
}

class _InvitationCountdownState extends ConsumerState<InvitationCountdown> {
  static const _tick = Duration(seconds: 30);

  Timer? _timer;
  bool _expiredReported = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_tick, (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    if (_left() <= Duration.zero && !_expiredReported) {
      _expiredReported = true;
      widget.onExpired();
    }
  }

  Duration _left() => widget.expiresAt.difference(ref.read(clockProvider)());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final left = _left();
    final text = left <= Duration.zero ? l10n.inviteExpired : l10n.inviteExpiresIn(InvitationTimeLeft.of(l10n, left));
    return Text(
      text,
      key: InvitationCountdown.labelKey,
      textAlign: TextAlign.center,
      style: TextStyle(color: widget.color, fontSize: 12, fontWeight: FontWeight.w600),
    );
  }
}
