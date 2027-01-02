import 'booking_extra.dart';
import 'occasion.dart';
import 'party_proposal.dart';
import 'party_status.dart';

class PartyRequest {
  const PartyRequest({
    required this.id,
    required this.businessId,
    required this.locationId,
    required this.locationName,
    required this.businessName,
    required this.askedFor,
    required this.partySize,
    required this.occasion,
    this.message,
    required this.contactPhone,
    this.extras = const [],
    required this.status,
    this.reason,
    this.proposal,
    this.bookingId,
  });

  factory PartyRequest.fromJson(Map<String, dynamic> json) => PartyRequest(
    id: json['id'] as String,
    businessId: json['businessId'] as String,
    locationId: json['locationId'] as String,
    locationName: json['locationName'] as String,
    businessName: json['businessDisplayName'] as String,
    askedFor: DateTime.parse(json['startsAt'] as String),
    partySize: (json['partySize'] as num).toInt(),
    occasion: Occasion.parse(json['occasion'] as String),
    message: json['message'] as String?,
    contactPhone: json['contactPhone'] as String,
    extras: BookingExtra.listFromJson(json['extras']),
    status: PartyStatus.parse(json['status'] as String),
    reason: json['reason'] as String?,
    proposal: PartyProposal.tryFromJson(json['proposal']),
    bookingId: json['bookingId'] as String?,
  );

  static const longestMessage = 500;

  final String id;
  final String businessId;
  final String locationId;
  final String locationName;
  final String businessName;
  final DateTime askedFor;
  final int partySize;
  final Occasion occasion;
  final String? message;
  final String contactPhone;
  final List<BookingExtra> extras;
  final PartyStatus status;
  final String? reason;
  final PartyProposal? proposal;
  final String? bookingId;

  DateTime get startsAt => proposal?.startsAt ?? askedFor;
}
