import 'package:amansi_network/amansi_network.dart';

import 'wishlist_page_dto.dart';

class WishlistRepository {
  WishlistRepository(this._client);

  static const fullCode = 'WISHLIST_FULL';
  static const pageSize = 20;
  static const _basePath = '/api/v1/customer/wishlist';

  final ApiClient _client;

  Future<WishlistPageDto> page({required int page, double? latitude, double? longitude}) async {
    final response = await _client.get(
      _basePath,
      queryParameters: {'page': page, 'size': pageSize, 'lat': ?latitude, 'lng': ?longitude},
    );
    return WishlistPageDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<bool> isWishlisted(String businessId) async {
    final response = await _client.get('$_basePath/$businessId');
    return (response.data as Map<String, dynamic>)['wishlisted'] as bool;
  }

  Future<void> add(String businessId) async {
    await _client.put('$_basePath/$businessId');
  }

  Future<void> remove(String businessId) async {
    await _client.delete('$_basePath/$businessId');
  }
}
