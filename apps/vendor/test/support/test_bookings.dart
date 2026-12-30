import 'package:amansi_bookings/amansi_bookings.dart';

import 'test_orders.dart';

BookingDto testBooking(
  String id, {
  BookingStatus status = BookingStatus.pending,
  Duration startsIn = const Duration(days: 1),
  int guests = 4,
  Occasion occasion = Occasion.birthday,
  String? note,
  String? reason,
  bool withDishes = false,
}) => BookingDto(
  id: id,
  locationId: 'badala',
  locationName: 'Badala',
  businessDisplayName: 'Chez Awa',
  startsAt: noon.add(startsIn),
  partySize: guests,
  occasion: occasion,
  note: note,
  contactPhone: '+22370000001',
  status: status,
  reason: reason,
  items: [
    if (withDishes)
      BookingItemDto(
        productId: 'riz',
        productName: 'Riz au gras',
        optionIds: const ['sauce'],
        optionNames: const ['Sauce à part'],
        quantity: 2,
        unitPrice: cfa(2500),
        lineTotal: cfa(5000),
      ),
  ],
  estimatedTotal: cfa(withDishes ? 5000 : 0),
  createdAt: noon,
);
