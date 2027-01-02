import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:vendor_app/features/bookings/data/booking_client.dart';
import 'package:vendor_app/features/bookings/data/vendor_party.dart';

import 'test_orders.dart';

VendorParty testParty(String id, {PartyStatus status = PartyStatus.waiting}) => VendorParty(
  client: const BookingClient(name: 'Awa Traoré', earlierVisits: 6),
  request: PartyRequest(
    id: id,
    businessId: 'biz-1',
    locationId: 'badalabougou',
    locationName: 'Badalabougou',
    businessName: 'Chez Fatou',
    askedFor: DateTime.utc(noon.year, noon.month, noon.day + 5, 19),
    partySize: 45,
    occasion: Occasion.birthday,
    message: 'Place pour danser',
    contactPhone: '+22370000001',
    extras: const [
      BookingExtra(
        id: 'e-1',
        name: 'Gâteau',
        price: MoneyDto(amountMinorUnits: 10000, currency: 'XOF'),
      ),
    ],
    status: status,
  ),
);
