import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:user_app/features/booking/data/booking_terms.dart';
import 'package:user_app/features/booking/data/new_party_request.dart';
import 'package:user_app/features/booking/data/party_repository.dart';

import 'build_party.dart';

class FakePartyRepository implements PartyRepository {
  BookingTerms terms = const BookingTerms(
    largestParty: 12,
    largestGroup: 200,
    extras: [
      ExtraOffer(
        id: 'cake',
        name: 'Gâteau',
        price: MoneyDto(amountMinorUnits: 10000, currency: 'XOF'),
        daysAhead: 2,
      ),
      ExtraOffer(
        id: 'song',
        name: 'Chanson',
        price: MoneyDto(amountMinorUnits: 0, currency: 'XOF'),
      ),
    ],
  );
  List<PartyRequest> parties = [];
  Exception? refusal;
  final List<NewPartyRequest> asked = [];
  final List<String> accepted = [];
  final List<String> cancelled = [];

  @override
  Future<BookingTerms> termsOf(String locationId) async => terms;

  @override
  Future<List<PartyRequest>> open() async => [...parties.where((party) => party.status.isOpen)];

  @override
  Future<PartyRequest> find(String partyId) async => parties.firstWhere((party) => party.id == partyId);

  @override
  Future<PartyRequest> ask(NewPartyRequest request) async {
    if (refusal case final refusal?) throw refusal;
    asked.add(request);
    return buildParty();
  }

  @override
  Future<PartyRequest> accept(String partyId, String proposalId) async {
    if (refusal case final refusal?) throw refusal;
    accepted.add(proposalId);
    return _become(buildParty(status: PartyStatus.accepted, bookingId: 'b-1'));
  }

  @override
  Future<PartyRequest> cancel(String partyId) async {
    cancelled.add(partyId);
    return _become(buildParty(status: PartyStatus.cancelled));
  }

  PartyRequest _become(PartyRequest party) {
    parties = [party];
    return party;
  }
}
