class LegDto {
  const LegDto({required this.distanceMeters, required this.minutes});

  factory LegDto.fromJson(Map<String, dynamic> json) =>
      LegDto(distanceMeters: (json['distanceMeters'] as num).toInt(), minutes: (json['minutes'] as num).toInt());

  static LegDto? fromJsonOrNull(Object? json) => json == null ? null : LegDto.fromJson(json as Map<String, dynamic>);

  final int distanceMeters;
  final int minutes;

  double get kilometers => distanceMeters / 1000;
}
