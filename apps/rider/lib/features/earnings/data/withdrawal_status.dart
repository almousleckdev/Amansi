enum WithdrawalStatus {
  requested('REQUESTED'),
  paid('PAID'),
  rejected('REJECTED');

  const WithdrawalStatus(this.apiValue);

  final String apiValue;

  static WithdrawalStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);
}
