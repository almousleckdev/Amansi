import 'package:amansi_network/amansi_network.dart';

import 'footprint_page_dto.dart';

class FootprintRepository {
  FootprintRepository(this._client);

  static const pageSize = 20;
  static const _basePath = '/api/v1/customer/footprints';

  final ApiClient _client;

  Future<FootprintPageDto> page({required int page, double? latitude, double? longitude}) async {
    final response = await _client.get(
      _basePath,
      queryParameters: {'page': page, 'size': pageSize, 'lat': ?latitude, 'lng': ?longitude},
    );
    return FootprintPageDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> record(String businessId) async {
    await _client.put('$_basePath/$businessId');
  }

  Future<void> remove(String businessId) async {
    await _client.delete('$_basePath/$businessId');
  }

  Future<void> clear() async {
    await _client.delete(_basePath);
  }
}
