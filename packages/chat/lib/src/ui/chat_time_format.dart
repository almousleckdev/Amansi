import 'package:flutter/widgets.dart';

import '../strings/chat_strings.dart';

class ChatTimeFormat {
  const ChatTimeFormat._();

  static String clock(BuildContext context, DateTime moment) {
    final local = moment.toLocal();
    return '${_two(local.hour)}:${_two(local.minute)}';
  }

  static String listStamp(BuildContext context, DateTime moment, DateTime now) {
    final local = moment.toLocal();
    return _sameDay(local, now.toLocal()) ? clock(context, moment) : ChatStrings.of(context).shortDate(local);
  }

  static String dayLabel(BuildContext context, DateTime moment, DateTime now) {
    final strings = ChatStrings.of(context);
    final local = moment.toLocal();
    final today = now.toLocal();
    if (_sameDay(local, today)) return strings.today;
    if (_sameDay(local, today.subtract(const Duration(days: 1)))) return strings.yesterday;
    return strings.longDate(local);
  }

  static bool sameDay(DateTime a, DateTime b) => _sameDay(a.toLocal(), b.toLocal());

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String length(Duration duration) =>
      '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
}
