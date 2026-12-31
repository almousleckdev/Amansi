enum Attendance {
  arrived('ARRIVED'),
  noShow('NO_SHOW');

  const Attendance(this.apiName);

  final String apiName;

  static Attendance? tryParse(String? value) => values.where((attendance) => attendance.apiName == value).firstOrNull;
}
