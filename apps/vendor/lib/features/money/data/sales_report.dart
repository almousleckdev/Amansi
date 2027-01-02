import 'channel_sales.dart';
import 'day_sales.dart';
import 'hour_orders.dart';
import 'ranked_sales.dart';
import 'report_reader.dart';
import 'sales_figures.dart';

class SalesReport {
  const SalesReport({
    required this.current,
    required this.previous,
    required this.daily,
    required this.dishes,
    required this.hourly,
    required this.locations,
    required this.delivery,
    required this.table,
  });

  factory SalesReport.fromJson(Map<String, dynamic> json) {
    final reader = ReportReader(json);
    return SalesReport(
      current: reader.figures('current'),
      previous: reader.figures('previous'),
      daily: reader.daily,
      dishes: reader.listOf('topProducts', RankedSales.dish),
      hourly: reader.listOf('hourly', (item, _) => HourOrders.fromJson(item)),
      locations: reader.locations,
      delivery: reader.channel('delivery'),
      table: reader.channel('table'),
    );
  }

  final SalesFigures current;
  final SalesFigures previous;
  final List<DaySales> daily;
  final List<RankedSales> dishes;
  final List<HourOrders> hourly;
  final List<RankedSales> locations;
  final ChannelSales delivery;
  final ChannelSales table;

  HourOrders? get busiestHour {
    HourOrders? busiest;
    for (final hour in hourly) {
      if (hour.orders > (busiest?.orders ?? 0)) busiest = hour;
    }
    return busiest;
  }
}
