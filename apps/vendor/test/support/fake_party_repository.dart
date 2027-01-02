import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/bookings/data/party_offer.dart';
import 'package:vendor_app/features/bookings/data/party_repository.dart';
import 'package:vendor_app/features/bookings/data/table_choice.dart';
import 'package:vendor_app/features/bookings/data/vendor_party.dart';

import 'test_party.dart';

class FakePartyRepository implements PartyRepository {
  List<VendorParty> parties = [];
  List<TableChoice> choices = [];
  ApiException? failure;
  final List<PartyOffer> offers = [];
  final Map<String, String> declined = {};

  @override
  Future<List<VendorParty>> open() async => [...parties.where((party) => party.request.status.isOpen)];

  @override
  Future<VendorParty> find(String partyId) async => parties.firstWhere((party) => party.request.id == partyId);

  @override
  Future<List<TableChoice>> tableChoices(String partyId, DateTime startsAt) async => choices;

  @override
  Future<void> propose(String partyId, PartyOffer offer) async {
    if (failure case final failure?) throw failure;
    offers.add(offer);
    parties = [testParty(partyId, status: PartyStatus.proposed)];
  }

  @override
  Future<void> decline(String partyId, String reason) async {
    declined[partyId] = reason;
    parties = [testParty(partyId, status: PartyStatus.declined)];
  }
}
