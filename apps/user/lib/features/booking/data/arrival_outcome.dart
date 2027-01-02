enum ArrivalOutcome {
  notExpected('NOT_EXPECTED'),
  arrived('ARRIVED'),
  otherTable('OTHER_TABLE');

  const ArrivalOutcome(this.apiValue);

  final String apiValue;

  static ArrivalOutcome parse(String value) => values.firstWhere((outcome) => outcome.apiValue == value);
}
