enum PartyStatus {
  waiting('WAITING'),
  proposed('PROPOSED'),
  accepted('ACCEPTED'),
  declined('DECLINED'),
  cancelled('CANCELLED'),
  expired('EXPIRED');

  const PartyStatus(this.apiValue);

  final String apiValue;

  bool get isOpen => this == waiting || this == proposed;

  static PartyStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);
}
