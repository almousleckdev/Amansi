import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DayFigures {
  const DayFigures({required this.sales, required this.orders, required this.averageOrder});

  factory DayFigures.fromJson(Map<String, dynamic> json) {
    final currency = json['currency'] as String;
    final figures = json['current'] as Map<String, dynamic>;
    MoneyDto money(String field) => MoneyDto(amountMinorUnits: (figures[field] as num).toInt(), currency: currency);
    return DayFigures(
      sales: money('foodSales'),
      orders: (figures['orders'] as num).toInt(),
      averageOrder: money('averageOrder'),
    );
  }

  final MoneyDto sales;
  final int orders;
  final MoneyDto averageOrder;
}
