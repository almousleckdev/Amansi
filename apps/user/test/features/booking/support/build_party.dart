import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

PartyRequest buildParty({PartyStatus status = PartyStatus.waiting, String? bookingId}) => PartyRequest(
  id: 'p-1',
  businessId: 'biz-1',
  locationId: 'loc-1',
  locationName: 'Badalabougou',
  businessName: 'Chez Fatou',
  askedFor: DateTime.utc(2026, 10, 30, 19),
  partySize: 45,
  occasion: Occasion.birthday,
  message: 'Place pour danser',
  contactPhone: '+22370000001',
  status: status,
  bookingId: bookingId,
  proposal: status == PartyStatus.proposed || status == PartyStatus.accepted
      ? PartyProposal(
          id: 'o-1',
          startsAt: DateTime.utc(2026, 10, 30, 20),
          included: 'Riz au gras et boissons',
          pricePerPerson: const MoneyDto(amountMinorUnits: 7500, currency: 'XOF'),
          wholeAddress: true,
          validUntil: DateTime.utc(2026, 10, 13, 8),
        )
      : null,
);
