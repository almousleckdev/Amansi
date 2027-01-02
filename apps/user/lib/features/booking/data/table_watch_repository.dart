import 'package:amansi_network/amansi_network.dart';

import 'table_watch.dart';
import 'table_watch_request.dart';

class TableWatchRepository {
  const TableWatchRepository(this._client);

  static const _path = '/api/v1/customer/table-watches';

  final ApiClient _client;

  Future<List<TableWatch>> list() async {
    final response = await _client.get(_path);
    return [for (final watch in response.data as List) TableWatch.fromJson(watch as Map<String, dynamic>)];
  }

  Future<void> watch(TableWatchRequest request) => _client.post(_path, data: request.toJson());

  Future<void> stop(String watchId) => _client.delete('$_path/$watchId');
}
