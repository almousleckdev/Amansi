class GeoPositionDto {
  const GeoPositionDto({required this.latitude, required this.longitude});

  factory GeoPositionDto.fromJson(Map<String, dynamic> json) =>
      GeoPositionDto(latitude: (json['latitude'] as num).toDouble(), longitude: (json['longitude'] as num).toDouble());

  final double latitude;
  final double longitude;
}
