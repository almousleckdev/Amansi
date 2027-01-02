import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'party_offer.dart';
import 'party_repository.dart';
import 'table_choice.dart';
import 'vendor_party.dart';

class ApiPartyRepository implements PartyRepository {
  const ApiPartyRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/parties';

  final ApiClient _client;

  @override
  Future<List<VendorParty>> open() async {
    final response = await _client.get(_root);
    return ApiPage.fromJson(response.data as Map<String, dynamic>, VendorParty.fromJson).items;
  }

  @override
  Future<VendorParty> find(String partyId) async {
    final response = await _client.get('$_root/$partyId');
    return VendorParty.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<TableChoice>> tableChoices(String partyId, DateTime startsAt) async {
    final response = await _client.get(
      '$_root/$partyId/tables',
      queryParameters: {'time': formatOperatingTime(startsAt)},
    );
    return TableChoice.listFromJson(response.data);
  }

  @override
  Future<void> propose(String partyId, PartyOffer offer) =>
      _client.put('$_root/$partyId/proposal', data: offer.toJson());

  @override
  Future<void> decline(String partyId, String reason) =>
      _client.post('$_root/$partyId/decline', data: {'reason': reason});
}
