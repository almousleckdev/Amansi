class Feast {
  const Feast({required this.id, required this.name, this.firstDay, this.lastDay});

  factory Feast.fromJson(Map<String, dynamic> json) => Feast(
    id: json['id'] as String,
    name: json['name'] as String,
    firstDay: _day(json['startsOn']),
    lastDay: _day(json['endsOn']),
  );

  final String id;
  final String name;
  final DateTime? firstDay;
  final DateTime? lastDay;

  static DateTime? _day(Object? json) => json == null ? null : DateTime.parse(json as String);
}
