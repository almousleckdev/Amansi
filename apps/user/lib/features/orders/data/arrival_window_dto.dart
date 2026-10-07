class ArrivalWindowDto {
  const ArrivalWindowDto({required this.earliest, required this.latest});

  factory ArrivalWindowDto.fromJson(Map<String, dynamic> json) => ArrivalWindowDto(
    earliest: DateTime.parse(json['earliest'] as String),
    latest: DateTime.parse(json['latest'] as String),
  );

  final DateTime earliest;
  final DateTime latest;
}
