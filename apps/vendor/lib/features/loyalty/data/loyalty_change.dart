class LoyaltyChange {
  const LoyaltyChange({required this.active, required this.visitsNeeded, required this.minimum, required this.dishId});

  final bool active;
  final int visitsNeeded;
  final int minimum;
  final String dishId;

  Map<String, dynamic> toJson() => {
    'active': active,
    'visitsNeeded': visitsNeeded,
    'minimumMinorUnits': minimum,
    'productId': dishId,
  };
}
