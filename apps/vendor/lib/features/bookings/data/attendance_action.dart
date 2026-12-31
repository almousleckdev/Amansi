enum AttendanceAction {
  arrived('ARRIVED'),
  noShow('NO_SHOW'),
  left('LEFT'),
  clear('CLEAR');

  const AttendanceAction(this.apiName);

  final String apiName;

  static List<AttendanceAction> listFromJson(List<dynamic> json) => [
    for (final action in values)
      if (json.contains(action.apiName)) action,
  ];
}
