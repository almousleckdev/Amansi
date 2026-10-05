enum HistoryOutcome {
  delivered('DELIVERED'),
  released('RELEASED'),
  inProgress('IN_PROGRESS');

  const HistoryOutcome(this.apiValue);

  final String apiValue;

  static HistoryOutcome parse(String value) => values.firstWhere((outcome) => outcome.apiValue == value);
}
