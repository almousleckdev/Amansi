enum ReferralStatus {
  pending('PENDING'),
  registered('REGISTERED'),
  qualified('QUALIFIED'),
  rewarded('REWARDED'),
  rejected('REJECTED'),
  expired('EXPIRED');

  const ReferralStatus(this.apiValue);

  final String apiValue;

  static ReferralStatus parse(String value) =>
      values.firstWhere((status) => status.apiValue == value, orElse: () => pending);
}
