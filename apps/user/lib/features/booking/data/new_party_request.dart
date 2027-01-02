import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class NewPartyRequest {
  const NewPartyRequest({
    required this.locationId,
    required this.startsAt,
    required this.partySize,
    required this.occasion,
    this.message,
    required this.contactPhone,
    this.extraIds = const [],
  });

  final String locationId;
  final DateTime startsAt;
  final int partySize;
  final Occasion occasion;
  final String? message;
  final String contactPhone;
  final List<String> extraIds;

  Map<String, dynamic> toJson() => {
    'locationId': locationId,
    'date': formatOperatingDate(operatingTime(startsAt)),
    'time': formatOperatingTime(startsAt),
    'partySize': partySize,
    'occasion': occasion.apiValue,
    'message': ?message,
    'contactPhone': contactPhone,
    'extras': extraIds,
  };
}
