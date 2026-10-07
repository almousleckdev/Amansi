import 'booking_details.dart';

class NewBookingRequest {
  const NewBookingRequest({required this.locationId, required this.details});

  final String locationId;
  final BookingDetails details;

  Map<String, dynamic> toJson() => {'locationId': locationId, ...details.toJson()};
}
