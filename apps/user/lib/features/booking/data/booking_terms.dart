import 'package:amansi_bookings/amansi_bookings.dart';

class BookingTerms {
  const BookingTerms({required this.largestParty, required this.largestGroup, this.extras = const []});

  factory BookingTerms.fromJson(Map<String, dynamic> json) => BookingTerms(
    largestParty: (json['largestParty'] as num).toInt(),
    largestGroup: (json['largestGroup'] as num).toInt(),
    extras: ExtraOffer.listFromJson(json['extras']),
  );

  final int largestParty;
  final int largestGroup;
  final List<ExtraOffer> extras;
}
