enum TablePayment {
  app('APP'),
  cash('CASH');

  const TablePayment(this.apiValue);

  final String apiValue;

  static TablePayment parse(String value) => values.firstWhere((payment) => payment.apiValue == value);
}
