class RoutePointDto {
  const RoutePointDto({required this.latitude, required this.longitude});

  factory RoutePointDto.fromJson(Map<String, dynamic> json) =>
      RoutePointDto(latitude: (json['latitude'] as num).toDouble(), longitude: (json['longitude'] as num).toDouble());

  final double latitude;
  final double longitude;
}
