import 'day_sales.dart';
import 'ranked_sales.dart';
import 'report_reader.dart';
import 'sales_figures.dart';

class EarningsReport {
  const EarningsReport({
    required this.current,
    required this.previous,
    required this.lifetime,
    required this.daily,
    required this.locations,
  });

  factory EarningsReport.fromJson(Map<String, dynamic> json) {
    final reader = ReportReader(json);
    return EarningsReport(
      current: reader.figures('current'),
      previous: reader.figures('previous'),
      lifetime: reader.figures('lifetime'),
      daily: reader.daily,
      locations: reader.locations,
    );
  }

  final SalesFigures current;
  final SalesFigures previous;
  final SalesFigures lifetime;
  final List<DaySales> daily;
  final List<RankedSales> locations;
}
