class VisitMarks {
  const VisitMarks({this.food, this.service, this.atmosphere});

  static VisitMarks? maybeFromJson(Object? json) => json is Map<String, dynamic>
      ? VisitMarks(
          food: (json['food'] as num?)?.toInt(),
          service: (json['service'] as num?)?.toInt(),
          atmosphere: (json['atmosphere'] as num?)?.toInt(),
        )
      : null;

  VisitMarks copyWith({int? food, int? service, int? atmosphere}) =>
      VisitMarks(food: food ?? this.food, service: service ?? this.service, atmosphere: atmosphere ?? this.atmosphere);

  final int? food;
  final int? service;
  final int? atmosphere;
}
