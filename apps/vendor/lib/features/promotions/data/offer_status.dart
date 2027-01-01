enum OfferStatus {
  draft('DRAFT'),
  active('ACTIVE'),
  paused('PAUSED'),
  ended('ENDED'),
  rejected('REJECTED');

  const OfferStatus(this.apiName);

  factory OfferStatus.fromApi(String name) => values.firstWhere(
    (status) => status.apiName == name,
    orElse: () => throw FormatException('unknown offer status', name),
  );

  final String apiName;
}
