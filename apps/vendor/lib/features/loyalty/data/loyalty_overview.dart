import 'loyalty_programme.dart';

class LoyaltyOverview {
  const LoyaltyOverview({required this.programme, required this.openCards, required this.giftsGiven});

  factory LoyaltyOverview.fromJson(Map<String, dynamic> json) => LoyaltyOverview(
    programme: json['programme'] == null ? null : LoyaltyProgramme.fromJson(json['programme'] as Map<String, dynamic>),
    openCards: (json['openCards'] as num).toInt(),
    giftsGiven: (json['giftsGiven'] as num).toInt(),
  );

  final LoyaltyProgramme? programme;
  final int openCards;
  final int giftsGiven;
}
