import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../data/board_order.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';

class OrderTiming {
  const OrderTiming({required this.label, required this.fraction, required this.isAlert});

  static const urgentBelow = Duration(minutes: 3);

  static OrderTiming? of(VendorOrder order, DateTime now) => switch (order.status) {
    OrderStatus.placed => toAnswer(order, now),
    OrderStatus.accepted || OrderStatus.preparing => _kitchen(order, now),
    _ => null,
  };

  static OrderTiming? toAnswer(BoardOrder order, DateTime now) {
    final respondBy = order.respondBy;
    if (respondBy == null) return null;
    final left = now.isAfter(respondBy) ? Duration.zero : respondBy.difference(now);
    return OrderTiming(
      label: formatCountdown(left),
      fraction: _share(left, respondBy.difference(order.receivedAt)),
      isAlert: left <= urgentBelow,
    );
  }

  static OrderTiming? _kitchen(VendorOrder order, DateTime now) {
    final expectedReadyAt = order.expectedReadyAt;
    if (expectedReadyAt == null) return null;
    final left = expectedReadyAt.difference(now);
    if (left.isNegative) return OrderTiming(label: '+${_minutes(-left)}', fraction: 1, isAlert: true);
    return OrderTiming(
      label: '${_minutes(left)}',
      fraction: _share(left, expectedReadyAt.difference(order.acceptedAt!)),
      isAlert: false,
    );
  }

  static int _minutes(Duration duration) => (duration.inSeconds / Duration.secondsPerMinute).ceil();

  static double _share(Duration left, Duration whole) =>
      whole <= Duration.zero ? 0 : (left.inMilliseconds / whole.inMilliseconds).clamp(0.0, 1.0);

  final String label;
  final double fraction;
  final bool isAlert;
}
