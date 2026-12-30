import 'dart:async';

import 'package:flutter/widgets.dart';

import 'alert_presenter.dart';
import 'push_registration.dart';
import 'push_tap.dart';

class PushListener extends StatefulWidget {
  const PushListener({
    super.key,
    required this.registration,
    required this.onArrival,
    required this.onTap,
    required this.child,
    this.enabled = true,
    this.presenter,
    this.shouldDisplay,
  });

  final PushRegistration registration;
  final void Function(PushTap push) onArrival;
  final void Function(PushTap push) onTap;
  final Widget child;
  final bool enabled;
  final AlertPresenter? presenter;
  final bool Function(PushTap push)? shouldDisplay;

  @override
  State<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends State<PushListener> {
  StreamSubscription<PushTap>? _arrivals;
  StreamSubscription<PushTap>? _taps;
  StreamSubscription<PushTap>? _alertTaps;
  bool _active = false;
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.enabled) return;
    _activate();
    _register();
  }

  @override
  void didUpdateWidget(PushListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled == widget.enabled) return;
    if (widget.enabled) {
      _activate();
      _register();
    } else {
      _deactivate();
    }
  }

  void _activate() {
    if (_active) return;
    _active = true;
    final gateway = widget.registration.gateway;
    _arrivals = gateway.arrivals.listen(_arrived);
    _taps = gateway.taps.listen((push) => widget.onTap(push));
    _alertTaps = widget.presenter?.taps.listen((push) => widget.onTap(push));
  }

  void _register() {
    final language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    _language = language;
    unawaited(widget.registration.start(locale: language));
  }

  void _arrived(PushTap push) {
    widget.onArrival(push);
    final presenter = widget.presenter;
    if (presenter == null) return;
    if (widget.shouldDisplay?.call(push) ?? true) unawaited(presenter.show(push));
  }

  void _deactivate() {
    if (!_active) return;
    _active = false;
    _language = null;
    unawaited(_arrivals?.cancel());
    unawaited(_taps?.cancel());
    unawaited(_alertTaps?.cancel());
    _arrivals = null;
    _taps = null;
    _alertTaps = null;
    unawaited(widget.registration.stop());
  }

  @override
  void dispose() {
    unawaited(_arrivals?.cancel());
    unawaited(_taps?.cancel());
    unawaited(_alertTaps?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
