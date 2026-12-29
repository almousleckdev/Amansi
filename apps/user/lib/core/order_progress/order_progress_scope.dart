import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../push/may_receive_pushes_provider.dart';
import 'order_progress_registration.dart';
import 'order_progress_registration_provider.dart';

class OrderProgressScope extends ConsumerStatefulWidget {
  const OrderProgressScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OrderProgressScope> createState() => _OrderProgressScopeState();
}

class _OrderProgressScopeState extends ConsumerState<OrderProgressScope> {
  late final OrderProgressRegistration _registration;
  bool? _active;

  @override
  void initState() {
    super.initState();
    _registration = ref.read(orderProgressRegistrationProvider);
    ref.listenManual(mayReceivePushesProvider, (_, next) => _follow(next.valueOrNull), fireImmediately: true);
  }

  void _follow(bool? allowed) {
    if (allowed == null || allowed == _active) return;
    _active = allowed;
    unawaited(allowed ? _registration.start() : _registration.stop());
  }

  @override
  void dispose() {
    unawaited(_registration.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
