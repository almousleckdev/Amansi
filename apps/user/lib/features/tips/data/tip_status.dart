enum TipStatus {
  pending('PENDING'),
  captured('CAPTURED'),
  failed('FAILED');

  const TipStatus(this.apiValue);

  final String apiValue;

  static TipStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);
}
