enum VisitOutcome {
  settled('SETTLED'),
  leftUnpaid('LEFT_UNPAID'),
  nothingOrdered('NOTHING_ORDERED');

  const VisitOutcome(this.apiName);

  final String apiName;

  static VisitOutcome? parse(String? name) => values.where((outcome) => outcome.apiName == name).firstOrNull;
}
