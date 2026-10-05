enum EarningsPeriod {
  today('TODAY'),
  week('WEEK'),
  month('MONTH');

  const EarningsPeriod(this.apiValue);

  final String apiValue;
}
