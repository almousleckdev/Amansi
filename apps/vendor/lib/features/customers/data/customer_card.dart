class CustomerCard {
  const CustomerCard({required this.visits, required this.visitsNeeded});

  factory CustomerCard.fromJson(Map<String, dynamic> json) =>
      CustomerCard(visits: (json['visits'] as num).toInt(), visitsNeeded: (json['visitsNeeded'] as num).toInt());

  final int visits;
  final int visitsNeeded;
}
