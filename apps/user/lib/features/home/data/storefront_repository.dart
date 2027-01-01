import 'package:amansi_network/amansi_network.dart';

import '../../restaurant/data/restaurant_menu_dto.dart';
import '../../table_visit/data/table_dto.dart';
import 'storefront_location_dto.dart';

class StorefrontRepository {
  StorefrontRepository(this._client);

  final ApiClient _client;
  static const _root = '/api/v1/customer/storefront';
  static const _basePath = '$_root/locations';

  Future<List<StorefrontLocationDto>> listNearby({double? latitude, double? longitude, String? categoryId}) async {
    final response = await _client.get(
      _basePath,
      queryParameters: {'lat': ?latitude, 'lng': ?longitude, 'categoryId': ?categoryId},
    );
    final items = (response.data as Map<String, dynamic>)['items'] as List;
    return items.map((json) => StorefrontLocationDto.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<RestaurantMenuDto> fetchMenu(String locationId, {double? latitude, double? longitude}) async {
    final response = await _client.get(
      '$_basePath/$locationId/menu',
      queryParameters: {'lat': ?latitude, 'lng': ?longitude},
    );
    return RestaurantMenuDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TableDto> fetchTable(String code) async {
    final response = await _client.get('$_root/tables/$code');
    return TableDto.fromJson(response.data as Map<String, dynamic>);
  }
}
