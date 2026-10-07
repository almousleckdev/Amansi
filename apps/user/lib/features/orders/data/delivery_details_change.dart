class DeliveryDetailsChange {
  const DeliveryDetailsChange({
    required this.landmark,
    this.street,
    this.neighborhood,
    this.city,
    this.buildingDetails,
    this.note,
    this.recipientName,
    this.recipientPhone,
  });

  final String landmark;
  final String? street;
  final String? neighborhood;
  final String? city;
  final String? buildingDetails;
  final String? note;
  final String? recipientName;
  final String? recipientPhone;

  Map<String, dynamic> toJson() => {
    'landmark': landmark,
    'street': street,
    'neighborhood': neighborhood,
    'city': city,
    'buildingDetails': buildingDetails,
    'note': note,
    'recipientName': recipientName,
    'recipientPhone': recipientPhone,
  };
}
