class HourOrders {
  const HourOrders({required this.weekday, required this.hour, required this.orders});

  factory HourOrders.fromJson(Map<String, dynamic> json) => HourOrders(
    weekday: (json['weekday'] as num).toInt(),
    hour: (json['hour'] as num).toInt(),
    orders: (json['orders'] as num).toInt(),
  );

  final int weekday;
  final int hour;
  final int orders;
}
