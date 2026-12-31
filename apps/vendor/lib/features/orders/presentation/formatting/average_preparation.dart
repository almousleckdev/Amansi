import '../../data/vendor_order.dart';

int? averagePreparationMinutes(Iterable<VendorOrder> orders) {
  final durations = [
    for (final order in orders)
      if ((order.acceptedAt, order.readyAt) case (final accepted?, final ready?)) ready.difference(accepted),
  ];
  if (durations.isEmpty) return null;
  final total = durations.fold(Duration.zero, (sum, duration) => sum + duration);
  return (total.inSeconds / durations.length / Duration.secondsPerMinute).round();
}
