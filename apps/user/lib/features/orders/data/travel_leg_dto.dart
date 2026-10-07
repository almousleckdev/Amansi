class TravelLegDto {
  const TravelLegDto({required this.distanceMeters, required this.minutes});

  factory TravelLegDto.fromJson(Map<String, dynamic> json) =>
      TravelLegDto(distanceMeters: (json['distanceMeters'] as num).toInt(), minutes: (json['minutes'] as num).toInt());

  final int distanceMeters;
  final int minutes;
}
