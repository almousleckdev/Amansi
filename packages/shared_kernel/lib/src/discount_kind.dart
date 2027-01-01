enum DiscountKind {
  percentage('PERCENTAGE'),
  fixed('FIXED'),
  oneFree('ONE_FREE'),
  setPrice('SET_PRICE');

  const DiscountKind(this.apiName);

  factory DiscountKind.fromApi(String name) => values.firstWhere(
    (kind) => kind.apiName == name,
    orElse: () => throw FormatException('unknown discount kind', name),
  );

  final String apiName;
}
