import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/orders/presentation/providers/active_order_id_provider.dart';
import '../../features/orders/presentation/screens/order_tracking_screen.dart';
import 'order_progress_api_provider.dart';
import 'order_progress_display_provider.dart';

class OrderProgressWatcher extends ConsumerStatefulWidget {
  const OrderProgressWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OrderProgressWatcher> createState() => _OrderProgressWatcherState();
}

class _OrderProgressWatcherState extends ConsumerState<OrderProgressWatcher> {
  late final OrderProgressDisplay _display;
  String? _followed;

  @override
  void initState() {
    super.initState();
    _display = ref.read(orderProgressDisplayProvider);
    _display.tappedOrder.addListener(_openTapped);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
  }

  @override
  void dispose() {
    _display.tappedOrder.removeListener(_openTapped);
    super.dispose();
  }

  void _openTapped() {
    final orderId = _display.tappedOrder.value;
    if (!mounted || orderId == null) return;
    _display.tappedOrder.value = null;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: orderId)));
  }

  void _follow(AsyncValue<String?> active) {
    if (active.isLoading || !active.hasValue) return;
    final orderId = active.value;
    final previous = _followed;
    _followed = orderId;
    if (previous != null && previous != orderId) unawaited(_show(previous));
    if (orderId != null) unawaited(_show(orderId));
  }

  Future<void> _show(String orderId) async {
    final language = Localizations.localeOf(context).languageCode;
    try {
      final card = await ref.read(orderProgressApiProvider).card(orderId, language: language);
      if (mounted) await _display.show(card);
    } on ApiException {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeOrderIdProvider, (_, next) => _follow(next));
    return widget.child;
  }
}
