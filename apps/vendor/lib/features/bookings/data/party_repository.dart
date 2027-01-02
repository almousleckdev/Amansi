import 'party_offer.dart';
import 'table_choice.dart';
import 'vendor_party.dart';

abstract interface class PartyRepository {
  Future<List<VendorParty>> open();

  Future<VendorParty> find(String partyId);

  Future<List<TableChoice>> tableChoices(String partyId, DateTime startsAt);

  Future<void> propose(String partyId, PartyOffer offer);

  Future<void> decline(String partyId, String reason);
}
