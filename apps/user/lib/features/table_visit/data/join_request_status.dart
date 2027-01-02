enum JoinRequestStatus {
  waiting('WAITING'),
  accepted('ACCEPTED'),
  refused('REFUSED'),
  closed('CLOSED');

  const JoinRequestStatus(this.apiValue);

  final String apiValue;

  static JoinRequestStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);
}
