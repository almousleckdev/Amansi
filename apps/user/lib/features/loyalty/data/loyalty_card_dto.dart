import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class LoyaltyCardDto {
  const LoyaltyCardDto({
    required this.id,
    required this.locationId,
    required this.businessName,
    required this.visits,
    required this.visitsNeeded,
    required this.dishName,
    required this.minimum,
  });

  factory LoyaltyCardDto.fromJson(Map<String, dynamic> json) => LoyaltyCardDto(
    id: json['id'] as String,
    locationId: json['locationId'] as String?,
    businessName: json['businessName'] as String,
    visits: (json['visits'] as num).toInt(),
    visitsNeeded: (json['visitsNeeded'] as num).toInt(),
    dishName: json['dishName'] as String,
    minimum: MoneyDto(
      amountMinorUnits: (json['minimumMinorUnits'] as num).toInt(),
      currency: json['currency'] as String,
    ),
  );

  final String id;
  final String? locationId;
  final String businessName;
  final int visits;
  final int visitsNeeded;
  final String dishName;
  final MoneyDto minimum;

  int get visitsLeft => visitsNeeded - visits;
}
