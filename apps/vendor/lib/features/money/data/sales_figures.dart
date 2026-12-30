import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class SalesFigures {
  const SalesFigures({
    required this.sales,
    required this.orders,
    required this.averageOrder,
    required this.refunded,
    required this.refundedOrders,
    required this.gross,
  });

  factory SalesFigures.fromJson(Map<String, dynamic> json, String currency) {
    MoneyDto money(String field) => MoneyDto(amountMinorUnits: (json[field] as num).toInt(), currency: currency);
    return SalesFigures(
      sales: money('foodSales'),
      orders: (json['orders'] as num).toInt(),
      averageOrder: money('averageOrder'),
      refunded: money('refundedFoodSales'),
      refundedOrders: (json['refundedOrders'] as num).toInt(),
      gross: money('grossFoodSales'),
    );
  }

  final MoneyDto sales;
  final int orders;
  final MoneyDto averageOrder;
  final MoneyDto refunded;
  final int refundedOrders;
  final MoneyDto gross;
}
