class VisitToReview {
  const VisitToReview({required this.id, required this.restaurantName, required this.endedAt, this.restaurantLogoUrl});

  factory VisitToReview.fromJson(Map<String, dynamic> json) => VisitToReview(
    id: json['id'] as String,
    restaurantName: json['restaurantName'] as String,
    restaurantLogoUrl: json['restaurantLogoUrl'] as String?,
    endedAt: DateTime.parse(json['endedAt'] as String),
  );

  final String id;
  final String restaurantName;
  final String? restaurantLogoUrl;
  final DateTime endedAt;
}
