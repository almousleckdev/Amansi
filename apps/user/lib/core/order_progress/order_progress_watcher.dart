import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/booking/presentation/screens/booking_screen.dart';
import '../../features/orders/presentation/providers/active_order_id_provider.dart';
import '../../features/orders/presentation/screens/order_tracking_screen.dart';
import 'current_bookings_provider.dart';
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
  final Map<ProgressSubject, Set<String>> _followed = {};

  @override
  void initState() {
    super.initState();
    _display = ref.read(orderProgressDisplayProvider);
    _display.tapped.addListener(_openTapped);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
  }

  @override
  void dispose() {
    _display.tapped.removeListener(_openTapped);
    super.dispose();
  }

  void _openTapped() {
    final target = _display.tapped.value;
    if (!mounted || target == null) return;
    _display.tapped.value = null;
    final screen = switch (target.subject) {
      ProgressSubject.order => OrderTrackingScreen(orderId: target.id),
      ProgressSubject.booking => BookingScreen(bookingId: target.id),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _follow(ProgressSubject subject, AsyncValue<Iterable<String>> current) {
    if (current.isLoading || !current.hasValue) return;
    final ids = current.requireValue.toSet();
    final previous = _followed[subject] ?? const <String>{};
    _followed[subject] = ids;
    for (final id in previous.union(ids)) {
      unawaited(_show((subject: subject, id: id)));
    }
  }

  Future<void> _show(ProgressTarget target) async {
    final language = Localizations.localeOf(context).languageCode;
    try {
      final card = await ref.read(orderProgressApiProvider).card(target, language: language);
      if (mounted) await _display.show(card);
    } on ApiException {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeOrderIdProvider, (_, next) => _follow(ProgressSubject.order, next.whenData((id) => [?id])));
    ref.listen(currentBookingsProvider, (_, next) => _follow(ProgressSubject.booking, next));
    return widget.child;
  }
}
