enum LocationStatus {
  open('OPEN'),
  paused('TEMPORARILY_UNAVAILABLE'),
  closed('CLOSED');

  const LocationStatus(this.apiName);

  factory LocationStatus.fromApi(String name) => values.firstWhere(
    (status) => status.apiName == name,
    orElse: () => throw FormatException('unknown location status', name),
  );

  final String apiName;

  List<LocationStatus> get choices => this == closed ? const [open, closed] : values;
}
