class OfferPeriod {
  const OfferPeriod({required this.start, required this.end});

  factory OfferPeriod.fromJson(Map<String, dynamic> json) => OfferPeriod(
    start: DateTime.parse(json['validFrom'] as String),
    end: DateTime.parse(json['validUntil'] as String),
  );

  OfferPeriod startingAt(DateTime moment) => OfferPeriod(start: moment, end: moment.add(end.difference(start)));

  bool matches(OfferPeriod other) => start.isAtSameMomentAs(other.start) && end.isAtSameMomentAs(other.end);

  final DateTime start;
  final DateTime end;

  Map<String, dynamic> toJson() => {
    'validFrom': start.toUtc().toIso8601String(),
    'validUntil': end.toUtc().toIso8601String(),
  };
}
