import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'channel_sales.dart';

class RankedSales {
  const RankedSales({required this.name, required this.count, required this.sales});

  factory RankedSales.dish(Map<String, dynamic> json, String currency) => RankedSales._read(json, 'quantity', currency);

  factory RankedSales.location(Map<String, dynamic> json, String currency) =>
      RankedSales._read(json, 'orders', currency);

  factory RankedSales.channel(String name, ChannelSales channel) =>
      RankedSales(name: name, count: channel.orders, sales: channel.sales);

  factory RankedSales._read(Map<String, dynamic> json, String countField, String currency) => RankedSales(
    name: json['name'] as String,
    count: (json[countField] as num).toInt(),
    sales: MoneyDto(amountMinorUnits: (json['foodSales'] as num).toInt(), currency: currency),
  );

  final String name;
  final int count;
  final MoneyDto sales;
}
