import 'occasion.dart';
import 'new_booking_item.dart';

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
