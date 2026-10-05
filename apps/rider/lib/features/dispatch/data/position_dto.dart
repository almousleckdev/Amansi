class PositionDto {
  const PositionDto({required this.latitude, required this.longitude, required this.reportedAt});

  factory PositionDto.fromJson(Map<String, dynamic> json) => PositionDto(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    reportedAt: DateTime.parse(json['reportedAt'] as String),
  );

  static PositionDto? fromJsonOrNull(Object? json) =>
      json == null ? null : PositionDto.fromJson(json as Map<String, dynamic>);

  final double latitude;
  final double longitude;
  final DateTime reportedAt;
}
