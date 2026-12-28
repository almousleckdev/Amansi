import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../providers/live_order_tracking_provider.dart';
import '../providers/order_tracking_provider.dart';
import '../widgets/order_tracking_body.dart';

class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracking = ref.watch(liveOrderTrackingProvider(orderId));
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: tracking.whenKeepingData(
        loading: () => const SafeArea(
          child: Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        ),
        error: (error, _) => SafeArea(
          child: ErrorRetryView(error: error, onRetry: () => ref.invalidate(orderTrackingProvider(orderId))),
        ),
        data: (value) =>
            OrderTrackingBody(tracking: value, onRefresh: () => ref.invalidate(orderTrackingProvider(orderId))),
      ),
    );
  }
}
