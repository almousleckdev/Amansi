enum ReviewKind {
  delivery('DELIVERY'),
  onSite('ON_SITE');

  const ReviewKind(this.apiValue);

  final String apiValue;

  static ReviewKind parse(Object? value) => value == onSite.apiValue ? onSite : delivery;
}
