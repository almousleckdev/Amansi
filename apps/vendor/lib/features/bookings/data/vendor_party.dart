import 'package:amansi_bookings/amansi_bookings.dart';

import 'booking_client.dart';

class VendorParty {
  const VendorParty({required this.request, this.client});

  factory VendorParty.fromJson(Map<String, dynamic> json) => VendorParty(
    request: PartyRequest.fromJson(json),
    client: switch (json['customer']) {
      final Map<String, dynamic> customer => BookingClient.fromJson(customer),
      _ => null,
    },
  );

  final PartyRequest request;
  final BookingClient? client;
}
