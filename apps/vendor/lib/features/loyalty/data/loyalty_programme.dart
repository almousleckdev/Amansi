class LoyaltyProgramme {
  const LoyaltyProgramme({
    required this.active,
    required this.visitsNeeded,
    required this.minimum,
    required this.dishId,
    required this.dishName,
  });

  factory LoyaltyProgramme.fromJson(Map<String, dynamic> json) => LoyaltyProgramme(
    active: json['active'] as bool,
    visitsNeeded: (json['visitsNeeded'] as num).toInt(),
    minimum: (json['minimumMinorUnits'] as num).toInt(),
    dishId: json['productId'] as String,
    dishName: json['dishName'] as String,
  );

  static const fewestVisits = 5;
  static const mostVisits = 20;
  static const usualVisits = 10;

  final bool active;
  final int visitsNeeded;
  final int minimum;
  final String dishId;
  final String dishName;
}
