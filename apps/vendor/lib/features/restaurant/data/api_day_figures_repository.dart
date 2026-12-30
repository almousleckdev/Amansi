import 'package:amansi_network/amansi_network.dart';

import 'day_figures.dart';
import 'day_figures_repository.dart';

class ApiDayFiguresRepository implements DayFiguresRepository {
  const ApiDayFiguresRepository(this._client);

  static final _root = ApiActor.vendor.apiRoot;

  final ApiClient _client;

  @override
  Future<DayFigures> salesOf(DateTime day) async {
    final date = day.toIso8601String().split('T').first;
    final response = await _client.get('$_root/analytics/sales', queryParameters: {'from': date, 'to': date});
    return DayFigures.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<double?> averageRating() async {
    final response = await _client.get('$_root/reviews', queryParameters: {'size': 1});
    final summary = (response.data as Map<String, dynamic>)['summary'] as Map<String, dynamic>;
    return (summary['count'] as num) == 0 ? null : (summary['average'] as num).toDouble();
  }
}
