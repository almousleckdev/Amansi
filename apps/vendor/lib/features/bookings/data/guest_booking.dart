import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class GuestBooking {
  const GuestBooking({
    required this.requestId,
    required this.locationId,
    required this.startsAt,
    required this.guests,
    required this.name,
    required this.phone,
    this.tableIds,
  });

  final String requestId;
  final String locationId;
  final DateTime startsAt;
  final int guests;
  final String name;
  final String phone;
  final List<String>? tableIds;

  Map<String, dynamic> toJson() => {
    'requestId': requestId,
    'locationId': locationId,
    'date': formatOperatingDate(operatingTime(startsAt)),
    'time': formatOperatingTime(startsAt),
    'partySize': guests,
    'name': name,
    'contactPhone': phone,
    'tableIds': ?tableIds,
  };
}
