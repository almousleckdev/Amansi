enum ProgressSubject {
  order('ORDER', 'orderId'),
  booking('BOOKING', 'bookingId');

  const ProgressSubject(this.wireName, this.idName);

  final String wireName;
  final String idName;

  String get pushType => '${wireName}_PROGRESS';

  static ProgressSubject? ofPushType(Object? type) {
    for (final subject in values) {
      if (subject.pushType == type) return subject;
    }
    return null;
  }

  static ProgressSubject parse(Object? wireName) => values.firstWhere((subject) => subject.wireName == wireName);
}
