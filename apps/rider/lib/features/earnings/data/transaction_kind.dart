enum TransactionKind {
  earning('EARNING'),
  tip('TIP'),
  withdrawal('WITHDRAWAL');

  const TransactionKind(this.apiValue);

  final String apiValue;

  static TransactionKind parse(String value) => values.firstWhere((kind) => kind.apiValue == value);
}
