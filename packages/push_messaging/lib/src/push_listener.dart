import 'dart:async';

import 'package:flutter/widgets.dart';

import 'push_registration.dart';
import 'push_tap.dart';

class PushListener extends StatefulWidget {
  const PushListener({
    super.key,
    required this.registration,
    required this.onArrival,
    required this.onTap,
    required this.child,
  });

  final PushRegistration registration;
  final void Function(PushTap push) onArrival;
  final void Function(PushTap push) onTap;
  final Widget child;

  @override
  State<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends State<PushListener> {
  StreamSubscription<PushTap>? _arrivals;
  StreamSubscription<PushTap>? _taps;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final gateway = widget.registration.gateway;
    _arrivals = gateway.arrivals.listen((push) => widget.onArrival(push));
    _taps = gateway.taps.listen((push) => widget.onTap(push));
    unawaited(widget.registration.start(locale: Localizations.localeOf(context).languageCode));
  }

  @override
  void dispose() {
    unawaited(_arrivals?.cancel());
    unawaited(_taps?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
