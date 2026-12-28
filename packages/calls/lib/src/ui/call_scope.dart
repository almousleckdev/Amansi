import 'dart:async';

import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_live_event.dart';
import '../registration/call_registration.dart';
import '../state/call_backoff.dart';
import '../state/call_availability_controller.dart';
import '../state/call_connection_provider.dart';
import '../state/call_controller.dart';
import '../state/call_registration_provider.dart';
import '../state/call_visible_provider.dart';

class CallScope extends ConsumerStatefulWidget {
  const CallScope({super.key, required this.enabled, required this.mayStart, required this.child});

  final bool? enabled;
  final Future<bool> Function() mayStart;
  final Widget child;

  @override
  ConsumerState<CallScope> createState() => _CallScopeState();
}

class _CallScopeState extends ConsumerState<CallScope> with WidgetsBindingObserver {
  late final CallController _calls;
  late final CallRegistration _registration;
  late final CallAvailabilityController _availability;
  TopicConnection? _connection;
  StreamSubscription<String>? _frames;
  final CallBackoff _backoff = CallBackoff();
  bool _active = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _calls = ref.read(callProvider.notifier);
    _registration = ref.read(callRegistrationProvider);
    _availability = ref.read(callAvailabilityProvider.notifier);
    unawaited(_startBeforeTheFirstScreen());
  }

  Future<void> _startBeforeTheFirstScreen() async {
    final allowed = await widget.mayStart();
    if (mounted && (widget.enabled ?? allowed)) _activate();
  }

  @override
  void didUpdateWidget(CallScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) scheduleMicrotask(_follow);
  }

  void _follow() {
    if (!mounted) return;
    if (widget.enabled ?? _active) {
      _activate();
    } else {
      _deactivate();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_active) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _catchUp();
      case AppLifecycleState.paused || AppLifecycleState.detached:
        if (!(ref.read(callProvider)?.isLive ?? false)) unawaited(_connection?.stop());
      case AppLifecycleState.inactive || AppLifecycleState.hidden:
        return;
    }
  }

  @override
  Future<bool> didPopRoute() async => ref.read(callVisibleProvider);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_active) unawaited(_registration.stop());
    _disconnect();
    super.dispose();
  }

  void _activate() {
    _active = true;
    _catchUp();
  }

  void _catchUp() {
    unawaited(_registration.start());
    unawaited(_calls.restore());
    unawaited(_connect());
  }

  Future<void> _connect() async {
    unawaited(_connection?.start());
    final availability = await _availability.refresh();
    if (!mounted || !_active || _connection != null) return;
    if (availability == null) return _backoff.retry(() => unawaited(_connect()));
    _backoff.reset();
    final connection = ref.read(callConnectionProvider)(availability.topic);
    _connection = connection;
    _frames = connection.frames.listen((frame) {
      final event = CallLiveEvent.parse(frame);
      if (event != null) _calls.onLive(event);
    });
    unawaited(connection.start());
  }

  void _deactivate() {
    if (!_active) return;
    _active = false;
    unawaited(_calls.hangUp());
    unawaited(_registration.stop());
    _disconnect();
    _availability.clear();
  }

  void _disconnect() {
    _backoff.reset();
    unawaited(_frames?.cancel());
    unawaited(_connection?.stop());
    _frames = null;
    _connection = null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
