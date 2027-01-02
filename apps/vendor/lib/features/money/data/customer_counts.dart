class CustomerCounts {
  const CustomerCounts({required this.firstTime, required this.returning});

  factory CustomerCounts.fromJson(Map<String, dynamic> json) =>
      CustomerCounts(firstTime: (json['newCustomers'] as num).toInt(), returning: (json['returning'] as num).toInt());

  final int firstTime;
  final int returning;
}
