import 'booking_dtos.dart';

class NewBookingItem {
  const NewBookingItem({required this.productId, required this.optionIds, required this.quantity});

  final String productId;
  final List<String> optionIds;
  final int quantity;

  Map<String, dynamic> toJson() => {'productId': productId, 'optionIds': optionIds, 'quantity': quantity};
}

class BookingDetails {
  const BookingDetails({
    required this.date,
    required this.time,
    required this.partySize,
    required this.occasion,
    this.note,
    required this.contactPhone,
    required this.items,
  });

  final String date;
  final String time;
  final int partySize;
  final Occasion occasion;
  final String? note;
  final String contactPhone;
  final List<NewBookingItem> items;

  Map<String, dynamic> toJson() => {
        'date': date,
        'time': time,
        'partySize': partySize,
        'occasion': occasion.apiValue,
        'note': ?note,
        'contactPhone': contactPhone,
        'items': items.map((item) => item.toJson()).toList(),
      };
}

class NewBookingRequest {
  const NewBookingRequest({required this.locationId, required this.details});

  final String locationId;
  final BookingDetails details;

  Map<String, dynamic> toJson() => {'locationId': locationId, ...details.toJson()};
}
