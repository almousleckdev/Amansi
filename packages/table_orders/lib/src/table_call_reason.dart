enum TableCallReason {
  question('QUESTION'),
  waterOrCutlery('WATER_OR_CUTLERY'),
  problemWithADish('PROBLEM_WITH_A_DISH'),
  other('OTHER');

  const TableCallReason(this.apiValue);

  final String apiValue;

  static TableCallReason parse(String value) =>
      values.firstWhere((reason) => reason.apiValue == value, orElse: () => other);
}
