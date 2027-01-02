import 'customer_card.dart';

class CustomerDetails {
  const CustomerDetails({
    required this.deliveries,
    required this.tableVisits,
    required this.lastVisitAt,
    required this.missedBookings,
    required this.giftReady,
    this.firstName,
    this.favouriteDish,
    this.card,
  });

  factory CustomerDetails.fromJson(Map<String, dynamic> json) => CustomerDetails(
    firstName: json['firstName'] as String?,
    deliveries: (json['deliveries'] as num).toInt(),
    tableVisits: (json['tableVisits'] as num).toInt(),
    lastVisitAt: DateTime.parse(json['lastVisitAt'] as String),
    favouriteDish: json['favouriteDish'] as String?,
    missedBookings: (json['missedBookings'] as num).toInt(),
    giftReady: json['giftReady'] as bool,
    card: json['card'] == null ? null : CustomerCard.fromJson(json['card'] as Map<String, dynamic>),
  );

  final String? firstName;
  final int deliveries;
  final int tableVisits;
  final DateTime lastVisitAt;
  final String? favouriteDish;
  final int missedBookings;
  final bool giftReady;
  final CustomerCard? card;
}
