import 'package:amansi_network/amansi_network.dart';

import '../../../core/json/json_list_reader.dart';
import 'campaign_dto.dart';
import 'customer_coupon_dto.dart';
import 'location_offers_dto.dart';
import 'nearby_promotions_dto.dart';
import 'new_restaurant_dto.dart';

class PromotionsRepository {
  PromotionsRepository(this._client);

  static const _batchSize = 50;

  final ApiClient _client;

  Future<Map<String, LocationOffersDto>> offersAt(List<String> locationIds) async {
    final offers = <String, LocationOffersDto>{};
    for (var start = 0; start < locationIds.length; start += _batchSize) {
      final batch = locationIds.skip(start).take(_batchSize).toList();
      final response = await _client.get('/api/v1/customer/offers', queryParameters: {'locationIds': batch.join(',')});
      for (final item in response.data as List) {
        final entry = LocationOffersDto.fromJson(item as Map<String, dynamic>);
        offers[entry.locationId] = entry;
      }
    }
    return offers;
  }

  Future<NearbyPromotionsDto> nearby({required double latitude, required double longitude}) async =>
      NearbyPromotionsDto.fromJson(await _around('promotions', latitude, longitude) as Map<String, dynamic>);

  Future<List<NewRestaurantDto>> newRestaurants({required double latitude, required double longitude}) async =>
      readObjectList(await _around('new-restaurants', latitude, longitude), NewRestaurantDto.fromJson);

  Future<List<CampaignDto>> campaigns({required double latitude, required double longitude}) async =>
      readObjectList(await _around('campaigns', latitude, longitude), CampaignDto.fromJson);

  Future<List<CustomerCouponDto>> myCoupons() async {
    final response = await _client.get('/api/v1/customer/coupons');
    return readObjectList(response.data, CustomerCouponDto.fromJson);
  }

  Future<CustomerCouponDto?> giftOfTheDay() async {
    final response = await _client.post('/api/v1/customer/coupons/gift');
    return switch (response.data) {
      final Map<String, dynamic> coupon => CustomerCouponDto.fromJson(coupon),
      _ => null,
    };
  }

  Future<dynamic> _around(String what, double latitude, double longitude) async {
    final response = await _client.get(
      '/api/v1/customer/storefront/$what',
      queryParameters: {'lat': latitude, 'lng': longitude},
    );
    return response.data;
  }
}
