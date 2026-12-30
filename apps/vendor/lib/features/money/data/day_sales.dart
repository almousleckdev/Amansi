import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DaySales {
  const DaySales({required this.date, required this.sales, required this.orders});

  factory DaySales.fromJson(Map<String, dynamic> json, String currency) => DaySales(
    date: DateTime.parse(json['date'] as String),
    sales: MoneyDto(amountMinorUnits: (json['foodSales'] as num).toInt(), currency: currency),
    orders: (json['orders'] as num).toInt(),
  );

  final DateTime date;
  final MoneyDto sales;
  final int orders;
}
