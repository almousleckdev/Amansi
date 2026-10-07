import '../../../core/network/api_client.dart';
import 'location_offers_dto.dart';

class PromotionsRepository {
  PromotionsRepository(this._client);

  static const _batchSize = 50;

  final ApiClient _client;

  Future<Map<String, LocationOffersDto>> offersAt(List<String> locationIds) async {
    final offers = <String, LocationOffersDto>{};
    for (var start = 0; start < locationIds.length; start += _batchSize) {
      final batch = locationIds.skip(start).take(_batchSize).toList();
      final response = await _client.get(
        '/api/v1/customer/offers',
        queryParameters: {'locationIds': batch.join(',')},
      );
      for (final item in response.data as List) {
        final entry = LocationOffersDto.fromJson(item as Map<String, dynamic>);
        offers[entry.locationId] = entry;
      }
    }
    return offers;
  }
}
