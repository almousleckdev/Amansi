import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';

import 'booking_terms.dart';
import 'new_party_request.dart';

class PartyRepository {
  const PartyRepository(this._client);

  static const _path = '/api/v1/customer/parties';

  final ApiClient _client;

  Future<BookingTerms> termsOf(String locationId) async {
    final response = await _client.get('/api/v1/customer/storefront/locations/$locationId/booking-terms');
    return BookingTerms.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<PartyRequest>> open() async {
    final response = await _client.get(_path);
    return ApiPage.fromJson(response.data as Map<String, dynamic>, PartyRequest.fromJson).items;
  }

  Future<PartyRequest> find(String partyId) async => _party((await _client.get('$_path/$partyId')).data);

  Future<PartyRequest> ask(NewPartyRequest request) async =>
      _party((await _client.post(_path, data: request.toJson())).data);

  Future<PartyRequest> accept(String partyId, String proposalId) async =>
      _party((await _client.post('$_path/$partyId/accept', data: {'proposalId': proposalId})).data);

  Future<PartyRequest> cancel(String partyId) async => _party((await _client.post('$_path/$partyId/cancel')).data);

  static PartyRequest _party(Object? body) => PartyRequest.fromJson(body as Map<String, dynamic>);
}
