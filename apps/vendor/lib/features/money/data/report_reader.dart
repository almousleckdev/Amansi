import 'channel_sales.dart';
import 'day_sales.dart';
import 'ranked_sales.dart';
import 'sales_figures.dart';

class ReportReader {
  const ReportReader(this._json);

  final Map<String, dynamic> _json;

  String get _currency => _json['currency'] as String;

  List<T> listOf<T>(String field, T Function(Map<String, dynamic> item, String currency) read) => [
    for (final item in _json[field] as List<dynamic>) read(item as Map<String, dynamic>, _currency),
  ];

  SalesFigures figures(String field) => SalesFigures.fromJson(_json[field] as Map<String, dynamic>, _currency);

  ChannelSales channel(String field) => ChannelSales.fromJson(_json[field] as Map<String, dynamic>, _currency);

  List<DaySales> get daily => listOf('daily', DaySales.fromJson);

  List<RankedSales> get locations => listOf('locations', RankedSales.location);
}
