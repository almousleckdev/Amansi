import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class ChannelSales {
  const ChannelSales({required this.orders, required this.sales});

  factory ChannelSales.fromJson(Map<String, dynamic> json, String currency) => ChannelSales(
    orders: (json['orders'] as num).toInt(),
    sales: MoneyDto(amountMinorUnits: (json['foodSales'] as num).toInt(), currency: currency),
  );

  final int orders;
  final MoneyDto sales;
}
