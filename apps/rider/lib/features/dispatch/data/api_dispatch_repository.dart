import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:dio/dio.dart';

import '../../../core/location/geo_position.dart';
import 'day_summary_dto.dart';
import 'delivery_dto.dart';
import 'dispatch_repository.dart';
import 'history_outcome.dart';
import 'history_page_dto.dart';
import 'location_fix_json.dart';
import 'offer_dto.dart';
import 'presence_dto.dart';

class ApiDispatchRepository implements DispatchRepository {
  ApiDispatchRepository(this._client);

  static const _presence = '/api/v1/driver/presence';
  static const _offers = '/api/v1/driver/offers';
  static const _deliveries = '/api/v1/driver/deliveries';

  final ApiClient _client;

  @override
  Future<PresenceDto> presence() async => PresenceDto.fromJson(_json(await _client.get(_presence)));

  @override
  Future<PresenceDto> goOnline(GeoPosition fix) async =>
      PresenceDto.fromJson(_json(await _client.post('$_presence/online', data: LocationFixJson.of(fix))));

  @override
  Future<PresenceDto> goOffline() async => PresenceDto.fromJson(_json(await _client.post('$_presence/offline')));

  @override
  Future<PresenceDto> reportLocation(GeoPosition fix) async =>
      PresenceDto.fromJson(_json(await _client.put('$_presence/location', data: LocationFixJson.of(fix))));

  @override
  Future<OfferDto?> currentOffer() async {
    final response = await _client.get('$_offers/current');
    return response.statusCode == 204 ? null : OfferDto.fromJson(_json(response));
  }

  @override
  Future<DeliveryDto> acceptOffer(String offerId) async =>
      DeliveryDto.fromJson(_json(await _client.post('$_offers/$offerId/accept')));

  @override
  Future<void> declineOffer(String offerId) async {
    await _client.post('$_offers/$offerId/decline');
  }

  @override
  Future<DeliveryDto?> currentDelivery() async {
    final response = await _client.get('$_deliveries/current');
    return response.statusCode == 204 ? null : DeliveryDto.fromJson(_json(response));
  }

  @override
  Future<DeliveryDto> advance(String deliveryId, DeliveryStatus expected) async => DeliveryDto.fromJson(
    _json(await _client.post('$_deliveries/$deliveryId/advance', data: {'expectedStatus': expected.apiValue})),
  );

  @override
  Future<DeliveryDto> complete(String deliveryId, String code) async =>
      DeliveryDto.fromJson(_json(await _client.post('$_deliveries/$deliveryId/complete', data: {'code': code})));

  @override
  Future<DeliveryDto> completeWithProof(String deliveryId, String code, String photoPath) async {
    final form = FormData.fromMap({'code': code, 'photo': await MultipartFile.fromFile(photoPath)});
    return DeliveryDto.fromJson(_json(await _client.post('$_deliveries/$deliveryId/complete-with-proof', data: form)));
  }

  @override
  Future<void> release(String deliveryId, String reason) async {
    await _client.post('$_deliveries/$deliveryId/release', data: {'reason': reason});
  }

  @override
  Future<HistoryPageDto> history(HistoryOutcome outcome, {int page = 0, int size = 20}) async =>
      HistoryPageDto.fromJson(
        _json(
          await _client.get(
            '$_deliveries/history',
            queryParameters: {'outcome': outcome.apiValue, 'page': page, 'size': size},
          ),
        ),
      );

  @override
  Future<void> removeFromHistory(String deliveryId) async {
    await _client.delete('$_deliveries/$deliveryId/history');
  }

  @override
  Future<DaySummaryDto> daySummary() async =>
      DaySummaryDto.fromJson(_json(await _client.get('/api/v1/driver/summary/today')));

  Map<String, dynamic> _json(Response<dynamic> response) => response.data as Map<String, dynamic>;
}
